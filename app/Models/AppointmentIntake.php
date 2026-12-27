<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AppointmentIntake extends Model
{
    protected $fillable = ['symptoms', 'duration', 'current_medicines'];
}