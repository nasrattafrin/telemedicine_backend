<?php

namespace App\Services\Payments;

use App\Models\Payment;
use App\Models\Refund;

/** Works without internet. It never runs on a real server. */
class DemoGateway implements PaymentGateway
{
    public function __construct()
    {
        abort_unless(app()->environment('local', 'testing'), 409, 'The demo payment is turned off.');
    }

    public function start(Payment $payment): string
    {
        return config('services.frontend_url')."/patient/demo-payment/{$payment->transaction_id}";
    }

    public function check(Payment $payment): array
    {
        return [
            'status' => $payment->gateway_response['demo_result'] ?? 'pending',
            'amount' => $payment->amount,
            'safe' => true,
            'details' => $payment->gateway_response ?? [],
        ];
    }

    public function refund(Refund $refund): array
    {
        return ['ok' => true, 'message' => ''];
    }
}