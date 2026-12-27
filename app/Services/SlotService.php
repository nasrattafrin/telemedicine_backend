<?php

namespace App\Services;

use App\Models\DoctorProfile;
use App\Models\Slot;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;

class SlotService
{
    public const TIMEZONE = 'Asia/Dhaka';
    public const DAYS_AHEAD = 30;
    private const TAKEN = ['held', 'booked'];

    public function addSchedule(DoctorProfile $doctor, array $data): void
    {
        $this->change($doctor, function (DoctorProfile $doctor) use ($data) {
            $overlaps = $doctor->schedules()
                ->where('weekday', $data['weekday'])
                ->where('start_time', '<', $data['end_time'])
                ->where('end_time', '>', $data['start_time'])
                ->exists();

            abort_if($overlaps, 409, 'This time overlaps with another schedule on the same day.');

            $doctor->schedules()->create($data);
        });
    }

    public function removeSchedule(DoctorProfile $doctor, int $id): void
    {
        $this->change($doctor, fn (DoctorProfile $doctor) => $doctor->schedules()->findOrFail($id)->delete());
    }

    public function addException(DoctorProfile $doctor, array $data): void
    {
        $this->change($doctor, function (DoctorProfile $doctor) use ($data) {
            if ($data['type'] === 'leave') {
                [$start, $end] = $this->range($data['date'], $data['start_time'] ?? null, $data['end_time'] ?? null);

                $booked = $doctor->slots()
                    ->whereIn('status', self::TAKEN)
                    ->where('starts_at', '<', $end)
                    ->where('ends_at', '>', $start)
                    ->count();

                // Patients who already booked are protected.
                abort_if($booked > 0, 409, "You have {$booked} booked visit(s) in this time. Move or cancel them first.");
            }

            $doctor->scheduleExceptions()->create($data);
        });
    }

    public function removeException(DoctorProfile $doctor, int $id): void
    {
        $this->change($doctor, fn (DoctorProfile $doctor) => $doctor->scheduleExceptions()->findOrFail($id)->delete());
    }

    /** Makes the slots of the next 30 days match the schedule. */
    public function sync(DoctorProfile $doctor): void
    {
        $this->change($doctor, fn () => null);
    }

    private function change(DoctorProfile $doctor, callable $callback): void
    {
        DB::transaction(function () use ($doctor, $callback) {
            $doctor = DoctorProfile::lockForUpdate()->findOrFail($doctor->id);

            abort_unless($doctor->verification_status === 'approved', 409, 'Your profile must be verified first.');

            $callback($doctor);
            $this->rebuild($doctor);
        });
    }

    private function rebuild(DoctorProfile $doctor): void
    {
        $existing = $doctor->slots()->where('starts_at', '>', now())->lockForUpdate()->get();
        $taken = $existing->whereIn('status', self::TAKEN);

        // Held and booked slots never move, so new slots go around them.
        $wanted = array_filter($this->wantedSlots($doctor), fn (array $slot) => ! $taken->contains(
            fn (Slot $busy) => $busy->starts_at < $slot['ends_at'] && $busy->ends_at > $slot['starts_at']
        ));

        foreach ($existing->whereNotIn('status', self::TAKEN) as $slot) {
            $key = $slot->starts_at->format('Y-m-d H:i:s');

            if (isset($wanted[$key])) {
                $slot->update(['ends_at' => $wanted[$key]['ends_at'], 'status' => 'open']);
                unset($wanted[$key]);
            } elseif (DB::table('appointments')->where('slot_id', $slot->id)->exists()) {
                // An old cancelled appointment still needs this row.
                $slot->update(['status' => 'blocked']);
            } else {
                $slot->delete();
            }
        }

        $doctor->slots()->createMany($wanted);
    }

    private function wantedSlots(DoctorProfile $doctor): array
    {
        $schedules = $doctor->schedules()->orderBy('start_time')->get();
        $exceptions = $doctor->scheduleExceptions()->get()->groupBy(fn ($item) => $item->date->format('Y-m-d'));
        $today = CarbonImmutable::now(self::TIMEZONE)->startOfDay();
        $result = [];

        for ($day = 0; $day < self::DAYS_AHEAD; $day++) {
            $date = $today->addDays($day);
            $dateText = $date->format('Y-m-d');
            $special = $exceptions->get($dateText, collect());

            $periods = $schedules->where('weekday', $date->dayOfWeek)
                ->map(fn ($item) => [$item->start_time, $item->end_time, $item->slot_minutes])
                ->concat($special->where('type', 'extra')->map(
                    fn ($item) => [$item->start_time, $item->end_time, $schedules->first()->slot_minutes ?? 15]
                ));

            $leaves = $special->where('type', 'leave')
                ->map(fn ($item) => $this->range($dateText, $item->start_time, $item->end_time));

            $daySlots = [];
            foreach ($periods as [$startTime, $endTime, $minutes]) {
                [$start, $periodEnd] = $this->range($dateText, $startTime, $endTime);

                for (; $start->addMinutes($minutes) <= $periodEnd; $start = $start->addMinutes($minutes)) {
                    $end = $start->addMinutes($minutes);
                    $overlaps = fn (array $other) => $other[0] < $end && $other[1] > $start;

                    if ($start <= now() || $leaves->contains($overlaps) || collect($daySlots)->contains($overlaps)) {
                        continue;
                    }

                    $daySlots[] = [$start, $end];
                    $result[$start->format('Y-m-d H:i:s')] = ['starts_at' => $start, 'ends_at' => $end, 'status' => 'open'];
                }
            }
        }

        return $result;
    }

    /** Changes a Dhaka date and time range to UTC. No time means the full day. */
    private function range(string $date, ?string $start, ?string $end): array
    {
        $day = CarbonImmutable::parse($date, self::TIMEZONE)->startOfDay();

        return [
            ($start ? $day->setTimeFromTimeString($start) : $day)->utc(),
            ($end ? $day->setTimeFromTimeString($end) : $day->addDay())->utc(),
        ];
    }
}