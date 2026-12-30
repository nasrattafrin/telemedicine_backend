<?php

use App\Models\DoctorProfile;
use App\Services\SlotService;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;
use App\Services\BookingService;
use App\Services\Payments\PaymentService;
use App\Services\ConsultationService;
use App\Models\Appointment;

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

Artisan::command('payments:check', function (PaymentService $service) {
    $this->info("{$service->checkOpenPayments()} open payment(s) checked.");
})->purpose('Check the payments of patients who closed the browser');

Schedule::command('payments:check')->everyTwoMinutes();
Artisan::command('visits:close', function (ConsultationService $service) {
    $this->info("{$service->closeOverdue()} old visit(s) checked.");
})->purpose('Close old visits and mark who was absent');

Schedule::command('visits:close')->everyTenMinutes();

// Test helper. It works only on a local computer.
Artisan::command('visit:now', function () {
    if (! app()->isLocal()) {
        return $this->error('This command works only on a local computer.');
    }

    $appointment = Appointment::with('slot')->latest('id')->first();

    if (! $appointment) {
        return $this->error('There is no appointment. Book one first.');
    }
    if ($appointment->status === 'pending_payment') {
        return $this->error("Appointment {$appointment->id} is not paid yet. Pay for it first.");
    }
    if (! in_array($appointment->status, ['confirmed', 'in_progress'], true)) {
        return $this->error("Appointment {$appointment->id} is closed ({$appointment->status}). Book a new one and pay.");
    }

    $appointment->slot->update(['starts_at' => now(), 'ends_at' => now()->addHours(2)]);
    $this->info("Appointment {$appointment->id} is open for the next 2 hours. Refresh the page.");
})->purpose('Open the newest paid visit now, for testing');