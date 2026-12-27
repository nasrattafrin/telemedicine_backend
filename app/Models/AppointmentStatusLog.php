<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AppointmentStatusLog extends Model
{
    protected $fillable = ['from_status', 'to_status', 'changed_by', 'reason'];
}