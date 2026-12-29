<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PrescriptionItem extends Model
{
    protected $fillable = ['medicine_id', 'dose', 'frequency', 'duration_days', 'instructions'];

    public function medicine(): BelongsTo
    {
        return $this->belongsTo(Medicine::class);
    }
}