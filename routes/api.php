<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\DoctorProfileController;
use App\Http\Controllers\DoctorVerificationController;
use App\Http\Controllers\PatientProfileController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\DoctorScheduleController;
use App\Http\Controllers\DoctorSearchController;
use App\Http\Controllers\AppointmentController;

Route::middleware('throttle:10,1')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
});

Route::get('/specialties', [DoctorProfileController::class, 'specialties']);
Route::get('/symptoms', [DoctorSearchController::class, 'symptoms']);
Route::get('/doctors', [DoctorSearchController::class, 'index']);
Route::get('/doctors/{doctor}/slots', [AppointmentController::class, 'slots']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::middleware('role:patient')->prefix('patient')->group(function () {
        Route::get('/profiles', [PatientProfileController::class, 'index']);
        Route::post('/profiles', [PatientProfileController::class, 'store']);
        Route::put('/profiles/{id}', [PatientProfileController::class, 'update'])->whereNumber('id');
        Route::delete('/profiles/{id}', [PatientProfileController::class, 'destroy'])->whereNumber('id');
        Route::post('/symptom-match', [DoctorSearchController::class, 'match']);
        Route::get('/booking-preview', [AppointmentController::class, 'preview']);
        Route::get('/appointments', [AppointmentController::class, 'patientIndex']);
        Route::post('/appointments', [AppointmentController::class, 'store']);
        Route::post('/appointments/{id}/cancel', [AppointmentController::class, 'patientCancel'])->whereNumber('id');
        Route::post('/appointments/{id}/reschedule', [AppointmentController::class, 'reschedule'])->whereNumber('id');
            });

    Route::middleware('role:doctor')->prefix('doctor')->group(function () {
        Route::get('/profile', [DoctorProfileController::class, 'show']);
        Route::put('/profile', [DoctorProfileController::class, 'update']);
        Route::post('/documents', [DoctorProfileController::class, 'upload']);
        Route::post('/profile/submit', [DoctorProfileController::class, 'submit']);
        Route::get('/schedule', [DoctorScheduleController::class, 'show']);
        Route::post('/schedule', [DoctorScheduleController::class, 'store']);
        Route::delete('/schedule/{id}', [DoctorScheduleController::class, 'destroy'])->whereNumber('id');
        Route::post('/exceptions', [DoctorScheduleController::class, 'storeException']);
        Route::delete('/exceptions/{id}', [DoctorScheduleController::class, 'destroyException'])->whereNumber('id');
        Route::get('/appointments', [AppointmentController::class, 'doctorIndex']);
        Route::post('/appointments/{id}/cancel', [AppointmentController::class, 'doctorCancel'])->whereNumber('id');
         });

    Route::middleware('role:admin')->prefix('admin')->group(function () {
        Route::get('/doctors', [DoctorVerificationController::class, 'index']);
        Route::post('/doctors/{doctor}/approve', [DoctorVerificationController::class, 'approve']);
        Route::post('/doctors/{doctor}/reject', [DoctorVerificationController::class, 'reject']);
        Route::patch('/documents/{document}', [DoctorVerificationController::class, 'reviewDocument']);
        Route::get('/documents/{document}/file', [DoctorVerificationController::class, 'file']);
    });
});