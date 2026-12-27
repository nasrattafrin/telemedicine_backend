<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class DoctorProfile extends Model
{
    // Verification fields are not fillable. Only an admin may change them.
    protected $fillable = [
        'bmdc_no', 'gender', 'qualifications', 'languages',
        'experience_years', 'fee', 'followup_days',
    ];

    protected function casts(): array
    {
        return ['languages' => 'array'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function specialties(): BelongsToMany
    {
        return $this->belongsToMany(Specialty::class, 'doctor_specialty', 'doctor_id', 'specialty_id');
    }

    public function documents(): HasMany
    {
        return $this->hasMany(DoctorDocument::class, 'doctor_id');

    }
        public function schedules(): HasMany
    {
        return $this->hasMany(DoctorSchedule::class, 'doctor_id');
    }

    public function scheduleExceptions(): HasMany
    {
        return $this->hasMany(ScheduleException::class, 'doctor_id');
    }

    public function slots(): HasMany
    {
        return $this->hasMany(Slot::class, 'doctor_id');
    }
}