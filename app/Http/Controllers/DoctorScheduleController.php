<?php

namespace App\Http\Controllers;

use App\Models\DoctorProfile;
use App\Services\SlotService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\ValidationException;

class DoctorScheduleController extends Controller
{
    // The doctor earns 85% after the 15% platform commission.
    private const DOCTOR_PERCENT = 85;

    public function __construct(private SlotService $service) {}

    public function show(Request $request): JsonResponse
    {
        $doctor = $this->doctor($request);
        $today = now(SlotService::TIMEZONE)->format('Y-m-d');
        $upcoming = $doctor->slots()->where('starts_at', '>', now());
        $open = (clone $upcoming)->where('status', 'open')->count();

        return response()->json(['data' => [
            'verified' => $doctor->verification_status === 'approved',
            'schedules' => $doctor->schedules()->orderBy('weekday')->orderBy('start_time')->get(),
            'exceptions' => $doctor->scheduleExceptions()->where('date', '>=', $today)->orderBy('date')->get(),
            'open_slots' => $open,
            'booked_slots' => (clone $upcoming)->where('status', 'booked')->count(),
            'possible_earning_bdt' => intdiv($open * $doctor->fee * self::DOCTOR_PERCENT, 10000),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'weekday' => ['required', 'integer', 'between:0,6'],
            'start_time' => ['required', 'date_format:H:i'],
            'end_time' => ['required', 'date_format:H:i', 'after:start_time'],
            'slot_minutes' => ['required', 'integer', 'in:10,15,20,30'],
        ]);

        $length = Carbon::parse($data['start_time'])->diffInMinutes(Carbon::parse($data['end_time']));
        if ($length < $data['slot_minutes']) {
            throw ValidationException::withMessages(['end_time' => 'The time must fit at least one visit.']);
        }

        $this->service->addSchedule($this->doctor($request), $data);

        return $this->show($request);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $this->service->removeSchedule($this->doctor($request), $id);

        return $this->show($request);
    }

    public function storeException(Request $request): JsonResponse
    {
        $today = now(SlotService::TIMEZONE);

        $data = $request->validate([
            'type' => ['required', 'in:leave,extra'],
            'date' => [
                'required', 'date_format:Y-m-d',
                'after_or_equal:'.$today->format('Y-m-d'),
                'before_or_equal:'.$today->addDays(90)->format('Y-m-d'),
            ],
            // An extra day needs both times. A leave without times is a full day.
            'start_time' => ['nullable', 'required_if:type,extra', 'required_with:end_time', 'date_format:H:i'],
            'end_time' => ['nullable', 'required_if:type,extra', 'required_with:start_time', 'date_format:H:i', 'after:start_time'],
        ]);

        $this->service->addException($this->doctor($request), $data);

        return $this->show($request);
    }

    public function destroyException(Request $request, int $id): JsonResponse
    {
        $this->service->removeException($this->doctor($request), $id);

        return $this->show($request);
    }

    private function doctor(Request $request): DoctorProfile
    {
        return $request->user()->doctorProfile()->firstOrFail();
    }
}