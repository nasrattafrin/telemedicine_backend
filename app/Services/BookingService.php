<?php

namespace App\Services;

use App\Models\Appointment;
use App\Models\DoctorProfile;
use App\Models\PatientProfile;
use App\Models\Slot;
use App\Models\Symptom;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use App\Models\Payment;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;

class BookingService
{
    public const HOLD_MINUTES = 10;
    public const LEAD_MINUTES = 15;
    public const JOIN_BEFORE_MINUTES = 10;
    public const JOIN_AFTER_MINUTES = 30;
    private const MAX_UNPAID = 2;
    private const MAX_RESCHEDULES = 2;
    private const FREE_CHANGE_HOURS = 6;
    private const OFFER_LEAD_MINUTES = 60;
    private const OFFER_MIN_GAIN_MINUTES = 60;
    private const MAX_OFFERS = 3;

    // Any status change that is not listed here is refused.
    private const NEXT_STATUS = [
        'pending_payment' => ['confirmed', 'expired', 'cancelled'],
        'confirmed' => ['in_progress', 'cancelled', 'patient_no_show', 'doctor_no_show'],
        'in_progress' => ['completed'],
    ];

    public function __construct(private SlotService $slots) {}

    public function book(User $user, array $data): Appointment
    {
        return DB::transaction(function () use ($user, $data) {
            // One account can make only one booking at a time.
            User::lockForUpdate()->findOrFail($user->id);

            $patient = $user->patientProfiles()->findOrFail($data['patient_profile_id']);
            $slot = $this->lockOpenSlot($data['slot_id']);
            $doctor = $this->bookableDoctor($slot->doctor_id);
            $symptoms = $this->symptomText($data);

            $this->mustNotOverlap($patient, $slot);

            $parent = $this->freeFollowupParent($patient, $doctor, $slot);

            if (! $parent) {
                $unpaid = Appointment::where('booked_by_user_id', $user->id)
                    ->where('status', 'pending_payment')->count();
                abort_if($unpaid >= self::MAX_UNPAID, 409, 'Pay for or cancel your other unpaid bookings first.');
            }

            $appointment = Appointment::create([
                'patient_profile_id' => $patient->id,
                'doctor_id' => $doctor->id,
                'slot_id' => $slot->id,
                'booked_by_user_id' => $user->id,
                'parent_appointment_id' => $parent?->id,
                'type' => $parent ? 'followup' : 'new',
                'status' => $parent ? 'confirmed' : 'pending_payment',
                // The fee is copied, so a later fee change has no effect here.
                'fee_snapshot' => $parent ? 0 : $doctor->fee,
            ]);

            $appointment->intake()->create([
                'symptoms' => $symptoms,
                'duration' => $data['duration'],
                'current_medicines' => $data['current_medicines'] ?? null,
            ]);
            $appointment->statusLogs()->create([
                'to_status' => $appointment->status,
                'changed_by' => $user->id,
                'reason' => $parent ? 'Free follow-up booked' : 'Slot held for payment',
            ]);

            $slot->update($parent
                ? ['status' => 'booked', 'held_until' => null]
                : ['status' => 'held', 'held_until' => now()->addMinutes(self::HOLD_MINUTES)]);

            return $appointment;
        }, 3);
    }

    /** Fee that the patient will see before booking. */
    public function preview(User $user, int $patientId, int $slotId): array
    {
        $patient = $user->patientProfiles()->findOrFail($patientId);
        $slot = Slot::findOrFail($slotId);
        $doctor = $this->bookableDoctor($slot->doctor_id);
        $free = (bool) $this->freeFollowupParent($patient, $doctor, $slot);

        return ['free_followup' => $free, 'fee_bdt' => $free ? 0 : intdiv($doctor->fee, 100)];
    }

    public function cancel(Appointment $appointment, User $user, string $reason, bool $byDoctor = false): Appointment
    {
        $appointment = DB::transaction(function () use ($appointment, $user, $reason, $byDoctor) {
            [$appointment, $slot] = $this->lock($appointment);

            abort_if($slot->starts_at <= now(), 409, 'This visit has already started.');

            $this->moveTo($appointment, 'cancelled', $user, $reason);

            // The patient gets everything back when the doctor cancels.
            $percent = $byDoctor ? 100 : $this->refundPercent($slot);
            $appointment->payments()->where('status', 'paid')->get()
                ->each(fn (Payment $payment) => $payment->requestRefund($percent, $reason));

            $this->release($slot);

            return $appointment;
        }, 3);

        $this->refreshSlots($appointment->doctor_id);

        return $appointment;
    }

        /**
     * Moves a visit to another time of the same doctor.
     * An earlier-slot offer does not use the reschedule limit.
     */
    public function reschedule(Appointment $appointment, int $newSlotId, User $user, bool $fromOffer = false): Appointment
    {
        $appointment = DB::transaction(function () use ($appointment, $newSlotId, $user, $fromOffer) {
            User::lockForUpdate()->findOrFail($user->id);

            // Always lock slots in the same order to avoid a deadlock.
            Slot::whereIn('id', [$appointment->slot_id, $newSlotId])->orderBy('id')->lockForUpdate()->get();

            [$appointment, $oldSlot] = $this->lock($appointment);
            $newSlot = $this->lockOpenSlot($newSlotId);

            if ($fromOffer) {
                abort_unless(
                    $this->offerQuery($appointment, $oldSlot)->whereKey($newSlot->id)->exists(),
                    409,
                    'This offer is no longer available.'
                );
            } else {
                abort_unless($this->canReschedule($appointment, $oldSlot), 409, 'This visit cannot be moved any more.');
            }

            abort_unless($newSlot->doctor_id === $appointment->doctor_id, 409, 'Choose a time of the same doctor.');
            $doctor = $this->bookableDoctor($appointment->doctor_id);
            $this->mustNotOverlap($appointment->patient, $newSlot, $appointment->id);

            // A free follow-up must stay inside the free period.
            if ($appointment->type === 'followup') {
                $lastDay = $appointment->parent->slot->starts_at->addDays($doctor->followup_days);
                abort_if($newSlot->starts_at > $lastDay, 409, 'This time is outside the free follow-up period.');
            }

            $newSlot->update(['status' => 'booked', 'held_until' => null]);
            $this->release($oldSlot);

            $appointment->update([
                'slot_id' => $newSlot->id,
                'reschedule_count' => $appointment->reschedule_count + ($fromOffer ? 0 : 1),
            ]);
            $appointment->statusLogs()->create([
                'from_status' => $appointment->status,
                'to_status' => $appointment->status,
                'changed_by' => $user->id,
                'reason' => ($fromOffer ? 'Took an earlier slot: ' : 'Moved ')
                    .'from '.$this->localTime($oldSlot).' to '.$this->localTime($newSlot),
            ]);

            return $appointment;
        }, 3);

        $this->refreshSlots($appointment->doctor_id);

        return $appointment;
    }

    /** Earlier times that became free after this visit was booked. */
    public function earlierSlots(Appointment $appointment): Collection
    {
        $doctor = $appointment->doctor;
        if ($doctor->verification_status !== 'approved' || $doctor->user->status !== 'active') {
            return collect();
        }

        return $this->offerQuery($appointment, $appointment->slot)
            ->orderBy('starts_at')
            ->get()
            ->reject(fn (Slot $slot) => $this->overlaps($appointment->patient, $slot, $appointment->id))
            ->take(self::MAX_OFFERS)
            ->values();
    }

    private function offerQuery(Appointment $appointment, Slot $current): Builder
    {
        return Slot::where('doctor_id', $appointment->doctor_id)
            ->when($appointment->status !== 'confirmed', fn (Builder $query) => $query->whereRaw('1 = 0'))
            ->where('status', 'open')
            // The patient needs time to get ready.
            ->where('starts_at', '>', now()->addMinutes(self::OFFER_LEAD_MINUTES))
            ->where('starts_at', '<=', $current->starts_at->copy()->subMinutes(self::OFFER_MIN_GAIN_MINUTES))
            // Times that were already free at booking are not offered.
            ->where('updated_at', '>=', $appointment->created_at);
    }

    /** Opens the slots that were held but not paid in time. */
    public function expireOverdue(): int
    {
        $overdue = Slot::where('status', 'held')->where('held_until', '<=', now())->get(['id', 'doctor_id']);

        foreach ($overdue as $item) {
            DB::transaction(function () use ($item) {
                $slot = Slot::lockForUpdate()->find($item->id);
                if (! $slot || $slot->status !== 'held' || $slot->held_until > now()) {
                    return;
                }

                $appointment = Appointment::where('slot_id', $slot->id)
                    ->where('status', 'pending_payment')->lockForUpdate()->first();
                if ($appointment) {
                    $this->moveTo($appointment, 'expired', null, 'Payment time is over');
                }
                $this->release($slot);
            }, 3);
        }

        $overdue->pluck('doctor_id')->unique()->each(fn (int $id) => $this->refreshSlots($id));

        return $overdue->count();
    }

    public function moveTo(Appointment $appointment, string $status, ?User $user, string $reason): void
    {
        $from = $appointment->status;
        abort_unless(in_array($status, self::NEXT_STATUS[$from] ?? [], true), 409, 'This change is not allowed now.');

        $appointment->update(['status' => $status]);
        $appointment->statusLogs()->create([
            'from_status' => $from,
            'to_status' => $status,
            'changed_by' => $user?->id,
            'reason' => $reason,
        ]);
    }

    public function refundPercent(Slot $slot): int
    {
        return $slot->starts_at >= now()->addHours(self::FREE_CHANGE_HOURS) ? 100 : 50;
    }

    public function present(Appointment $appointment): array
    {
        $appointment->loadMissing(['patient', 'doctor.user', 'slot', 'intake', 'statusLogs', 'payments.refund', 'consultation.prescriptions']);
        $refund = $appointment->payments->pluck('refund')->filter()->last();
        $slot = $appointment->slot;
        $patient = $appointment->patient;

        return [
            'id' => $appointment->id,
            'type' => $appointment->type,
            'status' => $appointment->status,
            'fee_bdt' => intdiv($appointment->fee_snapshot, 100),
            'starts_at' => $slot->starts_at,
            'ends_at' => $slot->ends_at,
            'held_until' => $appointment->status === 'pending_payment' ? $slot->held_until : null,
            'doctor' => ['id' => $appointment->doctor_id, 'name' => $appointment->doctor->user->name],
            'patient' => [
                'name' => $patient->name,
                'age' => $patient->date_of_birth->age,
                'gender' => $patient->gender,
                'blood_group' => $patient->blood_group,
            ],
            'intake' => $appointment->intake?->only(['symptoms', 'duration', 'current_medicines']),
            'can_join' => $this->canJoin($appointment, $slot),
            'prescription_id' => $appointment->consultation?->prescriptions->firstWhere('status', 'active')?->id,
            'can_cancel' => in_array($appointment->status, ['pending_payment', 'confirmed'], true) && $slot->starts_at > now(),
            'can_reschedule' => $this->canReschedule($appointment, $slot),
            'refund_percent' => $appointment->status === 'confirmed' && $appointment->fee_snapshot > 0
                ? $this->refundPercent($slot) : null,
            'refund' => $refund ? ['amount_bdt' => $refund->amount / 100, 'status' => $refund->status] : null,
            'history' => $appointment->statusLogs->sortBy('id')
                ->map->only(['id', 'to_status', 'reason', 'created_at'])->values(),
        ];
    }

    public function canJoin(Appointment $appointment, Slot $slot): bool
    {
        return in_array($appointment->status, ['confirmed', 'in_progress'], true)
            && $slot->starts_at <= now()->addMinutes(self::JOIN_BEFORE_MINUTES)
            && $slot->ends_at >= now()->subMinutes(self::JOIN_AFTER_MINUTES);
    }

    private function canReschedule(Appointment $appointment, Slot $slot): bool
    {
        return $appointment->status === 'confirmed'
            && $appointment->reschedule_count < self::MAX_RESCHEDULES
            && $slot->starts_at >= now()->addHours(self::FREE_CHANGE_HOURS);
    }

    private function lockOpenSlot(int $id): Slot
    {
        $slot = Slot::lockForUpdate()->find($id);

        abort_unless(
            $slot && $slot->status === 'open' && $slot->starts_at > now()->addMinutes(self::LEAD_MINUTES),
            409,
            'This time is no longer available. Please choose another one.'
        );

        return $slot;
    }

    /** Locks the slot first and the appointment second, everywhere. */
    public function lock(Appointment $appointment): array
    {
        $slot = Slot::lockForUpdate()->findOrFail($appointment->slot_id);
        $fresh = Appointment::lockForUpdate()->findOrFail($appointment->id);
        abort_unless($fresh->slot_id === $slot->id, 409, 'This visit was just changed. Please try again.');

        return [$fresh, $slot];
    }

    private function bookableDoctor(int $id): DoctorProfile
    {
        $doctor = DoctorProfile::with('user')->findOrFail($id);
        abort_unless(
            $doctor->verification_status === 'approved' && $doctor->user->status === 'active',
            409,
            'This doctor is not available now.'
        );

        return $doctor;
    }

       private function mustNotOverlap(PatientProfile $patient, Slot $slot, ?int $exceptId = null): void
    {
        abort_if($this->overlaps($patient, $slot, $exceptId), 409, "{$patient->name} already has a visit at this time.");
    }

    private function overlaps(PatientProfile $patient, Slot $slot, ?int $exceptId): bool
    {
        return Appointment::where('patient_profile_id', $patient->id)
            ->whereIn('status', Appointment::ACTIVE)
            ->when($exceptId, fn ($query) => $query->whereKeyNot($exceptId))
            ->whereHas('slot', fn ($query) => $query
                ->where('starts_at', '<', $slot->ends_at)->where('ends_at', '>', $slot->starts_at))
            ->exists();
    }

    /** One paid and completed visit gives one free follow-up. */
    private function freeFollowupParent(PatientProfile $patient, DoctorProfile $doctor, Slot $slot): ?Appointment
    {
        if ($doctor->followup_days === 0) {
            return null;
        }

        $used = Appointment::whereNotNull('parent_appointment_id')
            ->where('patient_profile_id', $patient->id)
            ->where('status', '!=', 'cancelled')
            ->pluck('parent_appointment_id');

        return Appointment::where('patient_profile_id', $patient->id)
            ->where('doctor_id', $doctor->id)
            ->where('type', 'new')
            ->where('status', 'completed')
            ->whereNotIn('id', $used)
            ->whereHas('slot', fn ($query) => $query
                ->where('starts_at', '<', $slot->starts_at)
                ->where('starts_at', '>=', $slot->starts_at->copy()->subDays($doctor->followup_days)))
            ->oldest('id')
            ->first();
    }

    private function symptomText(array $data): string
    {
        $symptoms = Symptom::findMany($data['symptom_ids'] ?? []);

        // The server checks this too, not only the page.
        abort_if(
            $symptoms->contains('is_emergency', true),
            409,
            'This may be an emergency. Call 999 or go to the nearest hospital now.'
        );

        return collect([$symptoms->pluck('name_en')->join(', '), $data['details'] ?? null])->filter()->join('. ');
    }

    private function release(Slot $slot): void
    {
        $slot->update(['status' => 'open', 'held_until' => null]);
    }

    /** A free slot may be outside the current schedule, so check it again. */
    private function refreshSlots(int $doctorId): void
    {
        $doctor = DoctorProfile::find($doctorId);
        if ($doctor?->verification_status === 'approved') {
            $this->slots->sync($doctor);
        }
    }

    private function localTime(Slot $slot): string
    {
        return $slot->starts_at->copy()->setTimezone(SlotService::TIMEZONE)->format('d M Y h:i A');
    }
}