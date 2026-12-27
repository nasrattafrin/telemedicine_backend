<?php

namespace App\Services;

use App\Models\DoctorProfile;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class DoctorVerificationService
{
    public const DOCUMENTS = [
        'bmdc_certificate' => 'BMDC certificate',
        'degree' => 'Degree certificate',
        'identity' => 'Identity document',
    ];

    /** Checklist of everything a doctor must finish before review. */
    public function checklist(DoctorProfile $doctor): array
    {
        $items = [
            ['label' => 'Qualifications', 'done' => filled($doctor->qualifications)],
            ['label' => 'Languages', 'done' => filled($doctor->languages)],
            ['label' => 'Consultation fee', 'done' => $doctor->fee > 0],
            ['label' => 'Specialty', 'done' => $doctor->specialties->isNotEmpty()],
        ];

        foreach (self::DOCUMENTS as $type => $label) {
            $document = $doctor->documents->firstWhere('type', $type);
            $items[] = ['label' => $label, 'done' => $document && $document->status !== 'rejected'];
        }

        return $items;
    }

    public function isComplete(DoctorProfile $doctor): bool
    {
        return collect($this->checklist($doctor))->every('done');
    }

    /** Refused documents still count here, so the admin can finish the review. */
    public function isSubmitted(DoctorProfile $doctor): bool
    {
        $detailsDone = collect($this->checklist($doctor))->take(4)->every('done');

        return $detailsDone && $doctor->documents->count() === count(self::DOCUMENTS);
    }

    public function updateProfile(DoctorProfile $doctor, array $data, array $specialtyIds): void
    {
        DB::transaction(function () use ($doctor, $data, $specialtyIds) {
            $doctor = $this->lock($doctor);
            $doctor->fill($data);

            $numberChanged = $doctor->isDirty('bmdc_no');
            $degreeChanged = $doctor->isDirty('qualifications');
            $doctor->save();

            $changes = $doctor->specialties()->sync($specialtyIds);
            $specialtyChanged = $changes['attached'] || $changes['detached'];

            // The matching document must be checked again.
            if ($numberChanged) {
                $this->recheckDocument($doctor, 'bmdc_certificate');
            }
            if ($degreeChanged) {
                $this->recheckDocument($doctor, 'degree');
            }

            // Fee, language and follow-up changes do not need a new review.
            if ($numberChanged || $degreeChanged || $specialtyChanged) {
                $this->returnToReview($doctor);
            }
        });
    }

    public function replaceDocument(DoctorProfile $doctor, string $type, UploadedFile $file): void
    {
        $path = $file->store("doctor-documents/{$doctor->id}", 'local');

        $oldPaths = DB::transaction(function () use ($doctor, $type, $path) {
            $doctor = $this->lock($doctor);
            $old = $doctor->documents()->where('type', $type)->get();

            // A new row gets a new id, so an admin cannot approve
            // a file that was replaced while it was open.
            $doctor->documents()->where('type', $type)->delete();
            $doctor->documents()->create(['type' => $type, 'file_path' => $path]);
            $doctor->touch();
            $this->returnToReview($doctor);

            return $old->pluck('file_path')->all();
        });

        Storage::disk('local')->delete($oldPaths);
    }

    /** A rejected doctor can enter the queue again after fixing everything. */
    public function submitAgain(DoctorProfile $doctor): void
    {
        DB::transaction(function () use ($doctor) {
            $doctor = $this->lock($doctor);

            abort_unless($doctor->verification_status === 'rejected', 409, 'Your profile is not rejected.');
            abort_unless($this->isComplete($doctor), 409, 'Finish every checklist item first.');

            $doctor->verification_status = 'pending';
            $doctor->rejection_reason = null;
            $doctor->save();
        });
    }

    public function reviewDocument(DoctorProfile $doctor, int $documentId, string $status, User $admin): void
    {
        DB::transaction(function () use ($doctor, $documentId, $status, $admin) {
            $doctor = $this->lock($doctor);
            $this->mustBePending($doctor);

            $document = $doctor->documents()->findOrFail($documentId);
            $document->status = $status;
            $document->reviewed_by = $admin->id;
            $document->save();
        });
    }

    public function approve(DoctorProfile $doctor): void
    {
        DB::transaction(function () use ($doctor) {
            $doctor = $this->lock($doctor);
            $this->mustBePending($doctor);

            $approved = $doctor->documents->where('status', 'approved')->pluck('type');
            $allApproved = collect(self::DOCUMENTS)->keys()->diff($approved)->isEmpty();

            abort_unless($this->isComplete($doctor) && $allApproved, 409, 'Approve all three documents first.');

            $doctor->verification_status = 'approved';
            $doctor->rejection_reason = null;
            $doctor->save();
        });
    }

    public function reject(DoctorProfile $doctor, string $reason): void
    {
        DB::transaction(function () use ($doctor, $reason) {
            $doctor = $this->lock($doctor);
            $this->mustBePending($doctor);

            $doctor->verification_status = 'rejected';
            $doctor->rejection_reason = $reason;
            $doctor->save();
        });
    }

    public function present(DoctorProfile $doctor): array
    {
        $doctor->load(['user', 'specialties', 'documents']);
        $checklist = $this->checklist($doctor);
        $done = collect($checklist)->where('done', true)->count();

        return [
            'id' => $doctor->id,
            'name' => $doctor->user->name,
            'phone' => $doctor->user->phone,
            'bmdc_no' => $doctor->bmdc_no,
            'gender' => $doctor->gender,
            'qualifications' => $doctor->qualifications,
            'languages' => $doctor->languages ?? [],
            'experience_years' => $doctor->experience_years,
            'fee_bdt' => intdiv($doctor->fee, 100),
            'followup_days' => $doctor->followup_days,
            'status' => $doctor->verification_status,
            'rejection_reason' => $doctor->rejection_reason,
            'specialties' => $doctor->specialties->map->only(['id', 'name_en'])->values(),
            'documents' => $doctor->documents->map->only(['id', 'type', 'status'])->values(),
            'checklist' => $checklist,
            'completion' => (int) round($done * 100 / count($checklist)),
            'waiting_hours' => (int) $doctor->updated_at->diffInHours(now()),
        ];
    }

    /** Only one change to a doctor can run at a time. */
    private function lock(DoctorProfile $doctor): DoctorProfile
    {
        return DoctorProfile::with(['specialties', 'documents'])->lockForUpdate()->findOrFail($doctor->id);
    }

    private function mustBePending(DoctorProfile $doctor): void
    {
        abort_unless($doctor->verification_status === 'pending', 409, 'This doctor is not waiting for review.');
    }

    private function returnToReview(DoctorProfile $doctor): void
    {
        if ($doctor->verification_status === 'approved') {
            $doctor->verification_status = 'pending';
            $doctor->save();
        }
    }

    private function recheckDocument(DoctorProfile $doctor, string $type): void
    {
        $doctor->documents()->where('type', $type)->where('status', 'approved')
            ->update(['status' => 'pending', 'reviewed_by' => null]);
    }
}