<?php

use App\Models\DoctorProfile;
use App\Services\SlotService;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;
use App\Services\BookingService;

Artisan::command('slots:generate', function (SlotService $service) {
    $doctors = DoctorProfile::where('verification_status', 'approved')->get();
    $doctors->each(fn (DoctorProfile $doctor) => $service->sync($doctor));
    $this->info("Slots updated for {$doctors->count()} doctor(s).");
})->purpose('Create the slots of the next 30 days');

// Adds one new day of slots every night in Dhaka time.
Schedule::command('slots:generate')->dailyAt('00:10')->timezone(SlotService::TIMEZONE);
Artisan::command('appointments:expire', function (BookingService $service) {
    $this->info("{$service->expireOverdue()} unpaid booking(s) expired.");
})->purpose('Open the slots that were not paid in time');

Schedule::command('appointments:expire')->everyMinute();