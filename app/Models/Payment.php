<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Payment extends Model
{
    protected $fillable = [
        'appointment_id', 'gateway', 'transaction_id', 'amount', 'status', 'verified_at', 'gateway_response',
    ];

    protected function casts(): array
    {
        return ['verified_at' => 'datetime', 'gateway_response' => 'array'];
    }

    public function appointment(): BelongsTo
    {
        return $this->belongsTo(Appointment::class);
    }

    public function refund(): HasOne
    {
        return $this->hasOne(Refund::class);
    }

    /** One payment can have only one refund. */
    public function requestRefund(int $percent, string $reason): void
    {
        if (! $this->refund()->exists()) {
            $this->refund()->create(['amount' => intdiv($this->amount * $percent, 100), 'reason' => $reason]);
        }
    }
}