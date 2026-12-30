<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\DoctorProfileController;
use App\Http\Controllers\DoctorVerificationController;
use App\Http\Controllers\PatientProfileController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\DoctorScheduleController;
use App\Http\Controllers\DoctorSearchController;
use App\Http\Controllers\AppointmentController;
use App\Http\Controllers\PaymentController;
use App\Http\Controllers\AllergyController;
use App\Http\Controllers\ConsultationController;
use App\Http\Controllers\PrescriptionController;

Route::middleware('throttle:10,1')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
});

Route::get('/specialties', [DoctorProfileController::class, 'specialties']);
Route::get('/symptoms', [DoctorSearchController::class, 'symptoms']);
Route::get('/doctors', [DoctorSearchController::class, 'index']);
Route::get('/doctors/{doctor}/slots', [AppointmentController::class, 'slots']);



// SSLCommerz calls these two without a login. The result is always checked with its server.
Route::middleware('throttle:60,1')->group(function () {
    Route::match(['get', 'post'], '/payments/return/{transactionId}', [PaymentController::class, 'return']);
    Route::post('/payments/ipn', [PaymentController::class, 'ipn']);
});
// A pharmacy opens this from the QR code.
Route::get('/verify/{code}', [PrescriptionController::class, 'verify'])->middleware('throttle:30,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);
        // Both people of a visit use these.
    Route::middleware('role:patient,doctor')->group(function () {
        Route::post('/visits/{id}/join', [ConsultationController::class, 'join'])->whereNumber('id');
        Route::post('/visits/{id}/sync', [ConsultationController::class, 'sync'])->whereNumber('id');
        Route::post('/visits/{id}/messages', [ConsultationController::class, 'sendMessage'])->whereNumber('id');
        Route::get('/messages/{message}/file', [ConsultationController::class, 'messageFile']);
        Route::get('/prescriptions/{prescription}', [PrescriptionController::class, 'show']);
    });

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
        Route::post('/appointments/{id}/pay', [PaymentController::class, 'pay'])->whereNumber('id');
        Route::post('/payments/{transactionId}/check', [PaymentController::class, 'check']);
        Route::post('/payments/{transactionId}/demo', [PaymentController::class, 'demo']);
        Route::get('/prescriptions', [PrescriptionController::class, 'patientIndex']);
        Route::get('/profiles/{id}/allergies', [AllergyController::class, 'index'])->whereNumber('id');
        Route::post('/profiles/{id}/allergies', [AllergyController::class, 'store'])->whereNumber('id');
        Route::delete('/profiles/{id}/allergies/{allergyId}', [AllergyController::class, 'destroy'])->whereNumber(['id', 'allergyId']);
        Route::get('/appointments/earlier-slots', [AppointmentController::class, 'earlierSlots']);
        Route::post('/appointments/{id}/earlier-slot', [AppointmentController::class, 'takeEarlierSlot'])->whereNumber('id');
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
        Route::get('/medicines', [PrescriptionController::class, 'medicines']);
        Route::put('/visits/{id}/notes', [ConsultationController::class, 'saveNotes'])->whereNumber('id');
        Route::post('/visits/{id}/complete', [ConsultationController::class, 'complete'])->whereNumber('id');
        Route::post('/visits/{id}/patient-absent', [ConsultationController::class, 'patientAbsent'])->whereNumber('id');
        Route::post('/visits/{id}/prescriptions', [PrescriptionController::class, 'store'])->whereNumber('id');
         });

    Route::middleware('role:admin')->prefix('admin')->group(function () {
        Route::get('/doctors', [DoctorVerificationController::class, 'index']);
        Route::post('/doctors/{doctor}/approve', [DoctorVerificationController::class, 'approve']);
        Route::post('/doctors/{doctor}/reject', [DoctorVerificationController::class, 'reject']);
        Route::patch('/documents/{document}', [DoctorVerificationController::class, 'reviewDocument']);
        Route::get('/documents/{document}/file', [DoctorVerificationController::class, 'file']);
        Route::get('/refunds', [PaymentController::class, 'refunds']);
        Route::post('/refunds/{id}/process', [PaymentController::class, 'processRefund'])->whereNumber('id');
    });
});