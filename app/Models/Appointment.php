<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Appointment extends Model
{
    public const ACTIVE = ['pending_payment', 'confirmed', 'in_progress'];

    protected $fillable = [
        'patient_profile_id', 'doctor_id', 'slot_id', 'booked_by_user_id', 'parent_appointment_id',
        'type', 'status', 'fee_snapshot', 'commission_percent', 'reschedule_count',
    ];

    public function patient(): BelongsTo
    {
        return $this->belongsTo(PatientProfile::class, 'patient_profile_id');
    }

    public function doctor(): BelongsTo
    {
        return $this->belongsTo(DoctorProfile::class, 'doctor_id');
    }

    public function slot(): BelongsTo
    {
        return $this->belongsTo(Slot::class);
    }

    public function parent(): BelongsTo
    {
        return $this->belongsTo(self::class, 'parent_appointment_id');
    }

    public function intake(): HasOne
    {
        return $this->hasOne(AppointmentIntake::class);
    }
        public function consultation(): HasOne
    {
        return $this->hasOne(Consultation::class);
    }

    public function messages(): HasMany
    {
        return $this->hasMany(Message::class);
    }
        public function payments(): HasMany
    {
        return $this->hasMany(Payment::class);
    }

    public function statusLogs(): HasMany
    {
        return $this->hasMany(AppointmentStatusLog::class);
    }
}