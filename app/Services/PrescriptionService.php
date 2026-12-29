<?php

namespace App\Services;

use App\Models\Appointment;
use App\Models\Medicine;
use App\Models\PatientProfile;
use App\Models\Prescription;
use App\Models\PrescriptionItem;
use App\Models\User;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class PrescriptionService
{
    private const CORRECTION_HOURS = 24;

    // Sample groups for the demo. A doctor or pharmacist must review them.
    private const ALLERGY_GROUPS = [
        'penicillin' => ['amoxicillin', 'ampicillin', 'cloxacillin', 'flucloxacillin'],
        'nsaid' => ['ibuprofen', 'naproxen', 'diclofenac', 'aspirin', 'ketorolac'],
    ];

    /** Returns warnings, and the prescription only when it was issued. */
    public function issue(Appointment $appointment, User $doctor, array $items, bool $confirmed): array
    {
        return DB::transaction(function () use ($appointment, $doctor, $items, $confirmed) {
            $appointment = Appointment::lockForUpdate()->findOrFail($appointment->id);
            $consultation = $appointment->consultation;

            $canWrite = $appointment->status === 'in_progress'
                || ($appointment->status === 'completed'
                    && $consultation->ended_at > now()->subHours(self::CORRECTION_HOURS));
            abort_unless($canWrite, 409, 'A prescription can be written only during the visit or within 24 hours after it.');

            $medicines = Medicine::findMany(array_column($items, 'medicine_id'))->keyBy('id');
            $warnings = $this->warnings($appointment, $medicines);
            if ($warnings && ! $confirmed) {
                return ['warnings' => $warnings, 'prescription' => null];
            }

            // An issued prescription never changes. A correction is a new version.
            $last = (int) $consultation->prescriptions()->max('version');
            $consultation->prescriptions()->update(['status' => 'replaced']);
            $prescription = $consultation->prescriptions()->create([
                'version' => $last + 1,
                'verify_code' => Str::random(40),
                'status' => 'active',
                'issued_at' => now(),
            ]);
            $prescription->items()->createMany($items);

            $appointment->statusLogs()->create([
                'from_status' => $appointment->status,
                'to_status' => $appointment->status,
                'changed_by' => $doctor->id,
                'reason' => 'Prescription version '.$prescription->version.' issued'
                    .($warnings ? ' after the doctor reviewed '.count($warnings).' warning(s)' : ''),
            ]);

            return ['warnings' => $warnings, 'prescription' => $this->present($prescription)];
        }, 3);
    }

    private function warnings(Appointment $appointment, Collection $medicines): array
    {
        $patient = $appointment->patient;
        $warnings = [];

        foreach ($medicines as $medicine) {
            foreach ($patient->allergies as $allergy) {
                $substance = strtolower(trim($allergy->substance));
                $blocked = [$substance, ...(self::ALLERGY_GROUPS[$substance] ?? [])];
                if (in_array(strtolower($medicine->brand_name), $blocked, true)
                    || array_intersect($blocked, $medicine->ingredients())) {
                    $warnings[] = "Allergy: {$patient->name} is allergic to {$allergy->substance}. {$medicine->brand_name} contains {$medicine->generic_name}.";
                }
            }
        }

        // The same ingredient under two brand names is easy to miss.
        $seen = [];
        foreach ($medicines as $medicine) {
            foreach ($medicine->ingredients() as $ingredient) {
                if (isset($seen[$ingredient])) {
                    $warnings[] = "Duplicate: {$seen[$ingredient]} and {$medicine->brand_name} both contain {$ingredient}.";
                }
                $seen[$ingredient] ??= $medicine->brand_name;
            }
        }

        foreach ($this->runningItems($patient, $appointment) as $item) {
            $same = array_intersect($item->medicine->ingredients(), array_keys($seen));
            foreach ($same as $ingredient) {
                $warnings[] = "Already taking: {$item->medicine->brand_name} from another prescription also contains {$ingredient}.";
            }
        }

        return array_values(array_unique($warnings));
    }

    /** Medicines of other active prescriptions that are not finished yet. */
    private function runningItems(PatientProfile $patient, Appointment $appointment): Collection
    {
        return Prescription::with('items.medicine')
            ->where('status', 'active')
            ->whereHas('consultation.appointment', fn ($query) => $query
                ->where('patient_profile_id', $patient->id)
                ->whereKeyNot($appointment->id))
            ->get()
            ->flatMap(fn (Prescription $prescription) => $prescription->items
                ->filter(fn (PrescriptionItem $item) => $prescription->issued_at->copy()->addDays($item->duration_days) > now()));
    }

    public function present(Prescription $prescription): array
    {
        $prescription->loadMissing(['items.medicine', 'consultation.appointment.patient', 'consultation.appointment.doctor.user']);
        $consultation = $prescription->consultation;
        $appointment = $consultation->appointment;

        return [
            'id' => $prescription->id,
            'version' => $prescription->version,
            'status' => $prescription->status,
            'verify_code' => $prescription->verify_code,
            'issued_at' => $prescription->issued_at,
            'diagnosis' => $consultation->diagnosis,
            'advice' => $consultation->advice,
            'patient' => [
                'name' => $appointment->patient->name,
                'age' => $appointment->patient->date_of_birth->age,
                'gender' => $appointment->patient->gender,
            ],
            'doctor' => $this->doctor($appointment),
            'items' => $this->items($prescription),
        ];
    }

    /** Public view for a pharmacy. It has no diagnosis and no full patient name. */
    public function presentPublic(Prescription $prescription): array
    {
        $prescription->loadMissing(['items.medicine', 'consultation.appointment.patient', 'consultation.appointment.doctor.user']);
        $appointment = $prescription->consultation->appointment;

        return [
            'status' => $prescription->status,
            'version' => $prescription->version,
            'issued_at' => $prescription->issued_at,
            'patient' => mb_substr($appointment->patient->name, 0, 1).'***',
            'doctor' => $this->doctor($appointment),
            'items' => $this->items($prescription),
        ];
    }

    private function doctor(Appointment $appointment): array
    {
        return [
            'name' => $appointment->doctor->user->name,
            'bmdc_no' => $appointment->doctor->bmdc_no,
            'qualifications' => $appointment->doctor->qualifications,
        ];
    }

    private function items(Prescription $prescription): Collection
    {
        return $prescription->items->map(fn (PrescriptionItem $item) => [
            'id' => $item->id,
            'medicine' => "{$item->medicine->brand_name} {$item->medicine->strength}",
            'generic_name' => $item->medicine->generic_name,
            'form' => $item->medicine->form,
            ...$item->only(['dose', 'frequency', 'duration_days', 'instructions']),
        ]);
    }
}