<?php

namespace App\Services\Payments;

use App\Models\Payment;
use App\Models\Refund;

interface PaymentGateway
{
    /** Returns the address of the payment page. */
    public function start(Payment $payment): string;

    /** Returns status (paid, failed or pending), amount in poisha, safe and details. */
    public function check(Payment $payment): array;

    /** Returns ok and message. */
    public function refund(Refund $refund): array;
}