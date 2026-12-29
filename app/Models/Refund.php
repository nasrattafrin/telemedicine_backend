<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Refund extends Model
{
    protected $fillable = ['amount', 'reason', 'status', 'processed_by'];

    protected $attributes = ['status' => 'requested'];

    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class);
    }
}