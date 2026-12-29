<?php

namespace App\Services;

use App\Models\Appointment;
use App\Models\Consultation;
use App\Models\Payment;
use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class ConsultationService
{
    private const DOCTOR_JOINED = 'Doctor joined the visit';
    private const PATIENT_JOINED = 'Patient joined the visit';
    private const PATIENT_WAIT_MINUTES = 10;
    private const PRESENCE_SECONDS = 15;

    public function __construct(private BookingService $booking) {}

    /** Finds a visit only when this user is a part of it. */
    public function find(User $user, int $id): Appointment
    {
        return Appointment::when(
            $user->role === 'doctor',
            fn ($query) => $query->where('doctor_id', $user->doctorProfile->id),
            fn ($query) => $query->where('booked_by_user_id', $user->id)
        )->findOrFail($id);
    }

    public function join(Appointment $appointment, User $user): Consultation
    {
        return DB::transaction(function () use ($appointment, $user) {
            [$appointment, $slot] = $this->booking->lock($appointment);

            abort_unless(
                $this->booking->canJoin($appointment, $slot),
                409,
                'The room opens 10 minutes before the visit.'
            );

            $consultation = Consultation::where('appointment_id', $appointment->id)->first()
                ?? $appointment->consultation()->create(['room_id' => (string) Str::uuid()]);

            $reason = $user->role === 'doctor' ? self::DOCTOR_JOINED : self::PATIENT_JOINED;
            if (! $this->hasLog($appointment, $reason)) {
                $appointment->statusLogs()->create([
                    'from_status' => $appointment->status,
                    'to_status' => $appointment->status,
                    'changed_by' => $user->id,
                    'reason' => $reason,
                ]);
            }

            // The visit starts only when both people are here.
            if ($appointment->status === 'confirmed'
                && $this->hasLog($appointment, self::DOCTOR_JOINED)
                && $this->hasLog($appointment, self::PATIENT_JOINED)) {
                $this->booking->moveTo($appointment, 'in_progress', null, 'Visit started');
                $consultation->update(['started_at' => now()]);
            }

            return $consultation;
        }, 3);
    }

    /** Keeps both browsers in contact. The call itself goes directly between them. */
    public function sync(Appointment $appointment, User $user, array $data): array
    {
        $me = $user->role === 'doctor' ? 'doctor' : 'patient';
        $other = $me === 'doctor' ? 'patient' : 'doctor';
        $key = "visit:{$appointment->id}:";
        $open = in_array($appointment->status, ['confirmed', 'in_progress'], true);

        if ($open) {
            Cache::put("{$key}{$me}", ['peer' => $data['peer'], 'mode' => $data['mode']], self::PRESENCE_SECONDS);
            // The doctor sends the offer and the patient sends the answer.
            if (! empty($data['signal'])) {
                Cache::put("{$key}signal:{$me}", $data['signal'], now()->addHour());
            }
        }

        $messages = $appointment->messages()->where('id', '>', $data['after'])->orderBy('id')->limit(100)->get();
        $appointment->messages()->whereNull('read_at')->where('sender_id', '!=', $user->id)
            ->where('id', '<=', $messages->last()?->id ?? $data['after'])->update(['read_at' => now()]);

        return [
            'status' => $appointment->status,
            'other' => $open ? Cache::get("{$key}{$other}") : null,
            'signal' => $open ? Cache::get("{$key}signal:{$other}") : null,
            'messages' => $messages->map(fn ($message) => [
                'id' => $message->id,
                'mine' => $message->sender_id === $user->id,
                'body' => $message->body,
                'has_file' => $message->attachment_path !== null,
                'created_at' => $message->created_at,
            ]),
        ];
    }

    public function complete(Appointment $appointment, User $doctor): void
    {
        DB::transaction(function () use ($appointment, $doctor) {
            [$appointment] = $this->booking->lock($appointment);
            abort_if(blank($appointment->consultation?->diagnosis), 409, 'Save the diagnosis before you finish the visit.');

            $this->booking->moveTo($appointment, 'completed', $doctor, 'Visit completed');
            $appointment->consultation->update(['ended_at' => now()]);
        }, 3);
    }

    /** The doctor must wait for 10 minutes before this is allowed. */
    public function markPatientAbsent(Appointment $appointment, User $doctor): void
    {
        DB::transaction(function () use ($appointment, $doctor) {
            [$appointment, $slot] = $this->booking->lock($appointment);

            $waited = $this->hasLog($appointment, self::DOCTOR_JOINED)
                && $slot->starts_at->copy()->addMinutes(self::PATIENT_WAIT_MINUTES) <= now();
            abort_unless($waited, 409, 'Join the visit and wait 10 minutes after the start time first.');
            abort_if($this->hasLog($appointment, self::PATIENT_JOINED), 409, 'The patient has already joined.');

            $this->booking->moveTo($appointment, 'patient_no_show', $doctor, 'The patient did not come');
        }, 3);
    }

    /** Closes old visits by itself and decides who was absent. */
    public function closeOverdue(): int
    {
        $limit = now()->subMinutes(BookingService::JOIN_AFTER_MINUTES);
        $old = Appointment::whereIn('status', ['confirmed', 'in_progress'])
            ->whereHas('slot', fn ($query) => $query->where('ends_at', '<', $limit))
            ->get();

        $old->each(fn (Appointment $item) => DB::transaction(function () use ($item) {
            [$appointment, $slot] = $this->booking->lock($item);

            if ($appointment->status === 'in_progress' && $slot->ends_at < now()->subHours(2)) {
                $this->booking->moveTo($appointment, 'completed', null, 'Closed automatically');
                $appointment->consultation->update(['ended_at' => now()]);
            } elseif ($appointment->status === 'confirmed' && $this->hasLog($appointment, self::DOCTOR_JOINED)) {
                $this->booking->moveTo($appointment, 'patient_no_show', null, 'The patient did not come');
            } elseif ($appointment->status === 'confirmed') {
                $this->booking->moveTo($appointment, 'doctor_no_show', null, 'The doctor did not come');
                $appointment->payments()->where('status', 'paid')->get()
                    ->each(fn (Payment $payment) => $payment->requestRefund(100, 'The doctor did not come'));
            }
        }, 3));

        return $old->count();
    }

    private function hasLog(Appointment $appointment, string $reason): bool
    {
        return $appointment->statusLogs()->where('reason', $reason)->exists();
    }
}