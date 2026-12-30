<?php

namespace App\Http\Controllers;

use App\Models\Appointment;
use App\Models\DoctorProfile;
use App\Models\Slot;
use App\Services\BookingService;
use App\Services\SlotService;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use App\Services\ConsultationService;

class AppointmentController extends Controller
{
    public function __construct(private BookingService $service) {}

    /** Public list of the free times of one doctor. */
    public function slots(Request $request, DoctorProfile $doctor): JsonResponse
    {
        $data = $request->validate(['date' => ['nullable', 'date_format:Y-m-d']]);
        abort_unless($doctor->verification_status === 'approved' && $doctor->user->status === 'active', 404);

        $this->service->expireOverdue();

        $byDate = $doctor->slots()
            ->where('status', 'open')
            ->where('starts_at', '>', now()->addMinutes(BookingService::LEAD_MINUTES))
            ->orderBy('starts_at')
            ->get()
            ->groupBy(fn ($slot) => $slot->starts_at->copy()->setTimezone(SlotService::TIMEZONE)->format('Y-m-d'));

        $date = $data['date'] ?? null;
        if (! $date || ! $byDate->has($date)) {
            $date = $byDate->keys()->first();
        }

        return response()->json(['data' => [
            'doctor' => [
                'id' => $doctor->id,
                'name' => $doctor->user->name,
                'qualifications' => $doctor->qualifications,
                'fee_bdt' => intdiv($doctor->fee, 100),
            ],
            'dates' => $byDate->keys(),
            'date' => $date,
            'slots' => $byDate->get($date, collect())->map->only(['id', 'starts_at', 'ends_at'])->values(),
        ]]);
    }

    public function preview(Request $request): JsonResponse
    {
        $data = $request->validate([
            'patient_profile_id' => ['required', 'integer'],
            'slot_id' => ['required', 'integer'],
        ]);

        return response()->json([
            'data' => $this->service->preview($request->user(), $data['patient_profile_id'], $data['slot_id']),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'patient_profile_id' => ['required', 'integer'],
            'slot_id' => ['required', 'integer'],
            'symptom_ids' => ['nullable', 'required_without:details', 'array', 'max:5'],
            'symptom_ids.*' => ['integer', 'distinct', 'exists:symptoms,id'],
            'details' => ['nullable', 'required_without:symptom_ids', 'string', 'max:1000'],
            'duration' => ['required', 'string', 'max:100'],
            'current_medicines' => ['nullable', 'string', 'max:1000'],
        ]);

        $this->service->expireOverdue();
        $appointment = $this->service->book($request->user(), $data);

        return response()->json(['data' => $this->service->present($appointment)], 201);
    }

    public function patientIndex(Request $request): JsonResponse
    {
        $this->service->expireOverdue();

        return $this->list($request, Appointment::where('booked_by_user_id', $request->user()->id));
    }

    public function doctorIndex(Request $request): JsonResponse
    {
        // Unpaid bookings are not shown to the doctor.
        return $this->list($request, Appointment::where('doctor_id', $request->user()->doctorProfile->id)
            ->whereNotIn('status', ['pending_payment', 'expired']));
    }

    public function patientCancel(Request $request, int $id): JsonResponse
    {
        $appointment = Appointment::where('booked_by_user_id', $request->user()->id)->findOrFail($id);
        $appointment = $this->service->cancel($appointment, $request->user(), 'Cancelled by the patient');

        return response()->json(['data' => $this->service->present($appointment)]);
    }

    public function doctorCancel(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['reason' => ['required', 'string', 'min:5', 'max:200']]);
        $appointment = Appointment::where('doctor_id', $request->user()->doctorProfile->id)
            ->where('status', '!=', 'pending_payment')->findOrFail($id);
        $appointment = $this->service->cancel($appointment, $request->user(), 'Cancelled by the doctor: '.$data['reason'], true);

        return response()->json(['data' => $this->service->present($appointment)]);
    }

    public function reschedule(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['slot_id' => ['required', 'integer']]);
        $appointment = Appointment::where('booked_by_user_id', $request->user()->id)->findOrFail($id);
        $appointment = $this->service->reschedule($appointment, $data['slot_id'], $request->user());

        return response()->json(['data' => $this->service->present($appointment)]);
    }
        /** Earlier times for all upcoming visits of this account. */
    public function earlierSlots(Request $request): JsonResponse
    {
        $this->service->expireOverdue();

        $offers = Appointment::with(['doctor.user', 'slot', 'patient'])
            ->where('booked_by_user_id', $request->user()->id)
            ->where('status', 'confirmed')
            ->whereHas('slot', fn (Builder $query) => $query->where('starts_at', '>', now()))
            ->get()
            ->map(fn (Appointment $appointment) => [
                'appointment_id' => $appointment->id,
                'slots' => $this->service->earlierSlots($appointment)->map(fn (Slot $slot) => [
                    'id' => $slot->id,
                    'starts_at' => $slot->starts_at,
                    'refund_percent' => $this->service->refundPercent($slot),
                ]),
            ])
            ->filter(fn (array $offer) => $offer['slots']->isNotEmpty())
            ->values();

        return response()->json(['data' => $offers]);
    }

    public function takeEarlierSlot(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['slot_id' => ['required', 'integer']]);
        $appointment = Appointment::where('booked_by_user_id', $request->user()->id)->findOrFail($id);
        $appointment = $this->service->reschedule($appointment, $data['slot_id'], $request->user(), true);

        return response()->json(['data' => $this->service->present($appointment)]);
    }

       private function list(Request $request, Builder $query): JsonResponse
    {
        app(ConsultationService::class)->closeOverdue();

        $data = $request->validate(['when' => ['required', 'in:upcoming,past']]);
        $upcoming = $data['when'] === 'upcoming';

        $active = fn (Builder $query) => $query->whereIn('status', Appointment::ACTIVE)
            ->whereHas('slot', fn (Builder $query) => $query
                ->where('ends_at', '>', now()->subMinutes(BookingService::JOIN_AFTER_MINUTES)));

        $appointments = $query
            ->when($upcoming, fn (Builder $query) => $query->where($active), fn (Builder $query) => $query->whereNot($active))
            ->orderBy(
                Slot::select('starts_at')->whereColumn('slots.id', 'appointments.slot_id'),
                $upcoming ? 'asc' : 'desc'
            )
            ->with(['patient', 'doctor.user', 'slot', 'intake', 'statusLogs', 'payments.refund', 'consultation.prescriptions'])
            ->limit(50)
            ->get();

        return response()->json(['data' => $appointments->map(fn (Appointment $item) => $this->service->present($item))]);
    }
}