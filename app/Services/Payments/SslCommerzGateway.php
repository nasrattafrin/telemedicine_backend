<?php

namespace App\Services\Payments;

use App\Models\Payment;
use App\Models\Refund;
use Illuminate\Support\Facades\Http;
use RuntimeException;

class SslCommerzGateway implements PaymentGateway
{
    private const QUERY_PATH = '/validator/api/merchantTransIDvalidationAPI.php';

    public function start(Payment $payment): string
    {
        $user = $payment->appointment->patient->account;
        $returnUrl = url("/api/payments/return/{$payment->transaction_id}");

        $data = [
            ...$this->store(),
            'total_amount' => $this->taka($payment->amount),
            'currency' => 'BDT',
            'tran_id' => $payment->transaction_id,
            'success_url' => $returnUrl,
            'fail_url' => $returnUrl,
            'cancel_url' => $returnUrl,
            // No medical information is sent to the gateway.
            'product_name' => 'Doctor consultation',
            'product_category' => 'Service',
            'product_profile' => 'non-physical-goods',
            'shipping_method' => 'NO',
            'cus_name' => mb_substr($user->name, 0, 50),
            'cus_email' => $user->email && strlen($user->email) <= 50 ? $user->email : 'patient@example.com',
            'cus_phone' => $user->phone,
            'cus_add1' => 'Dhaka',
            'cus_city' => 'Dhaka',
            'cus_postcode' => '1000',
            'cus_country' => 'Bangladesh',
        ];

        // SSLCommerz cannot reach a local computer, so this is only for a real server.
        if (! app()->isLocal()) {
            $data['ipn_url'] = url('/api/payments/ipn');
        }

        $answer = Http::asForm()->timeout(20)->post($this->url('/gwprocess/v4/api.php'), $data)->throw()->json();

        if (($answer['status'] ?? '') !== 'SUCCESS' || empty($answer['GatewayPageURL'])) {
            throw new RuntimeException('SSLCommerz: '.($answer['failedreason'] ?? 'unknown error'));
        }

        return $answer['GatewayPageURL'];
    }

    /** Asks SSLCommerz directly. Data from the browser is never trusted. */
    public function check(Payment $payment): array
    {
        $answer = $this->query(['tran_id' => $payment->transaction_id]);
        $attempts = collect($answer['element'] ?? [])->where('tran_id', $payment->transaction_id);
        $paid = $attempts->first(fn (array $item) => in_array($item['status'] ?? '', ['VALID', 'VALIDATED'], true));

        if (! $paid) {
            $failed = $attempts->isNotEmpty() && $attempts->every('status', 'FAILED');

            return ['status' => $failed ? 'failed' : 'pending'];
        }

        $isTaka = ($paid['currency_type'] ?? $paid['currency'] ?? '') === 'BDT';

        return [
            'status' => 'paid',
            'amount' => $isTaka ? (int) round((float) $paid['amount'] * 100) : 0,
            'safe' => (string) ($paid['risk_level'] ?? '0') === '0',
            // The card number is not saved.
            'details' => array_intersect_key($paid, array_flip([
                'status', 'val_id', 'bank_tran_id', 'amount', 'card_type', 'tran_date', 'risk_level', 'risk_title',
            ])),
        ];
    }

    public function refund(Refund $refund): array
    {
        $answer = $this->query([
            'bank_tran_id' => $refund->payment->gateway_response['bank_tran_id'] ?? '',
            // The same number is used on a retry, so one refund is not paid twice.
            'refund_trans_id' => 'RF'.$refund->id,
            'refund_amount' => $this->taka($refund->amount),
            'refund_remarks' => $refund->reason,
            'refe_id' => (string) $refund->id,
        ]);

        return [
            'ok' => in_array($answer['status'] ?? '', ['success', 'processing'], true),
            'message' => $answer['errorReason'] ?? 'The gateway refused the refund.',
        ];
    }

    private function query(array $data): array
    {
        $answer = Http::timeout(20)
            ->get($this->url(self::QUERY_PATH), [...$this->store(), ...$data, 'v' => 1, 'format' => 'json'])
            ->throw()->json();

        if (($answer['APIConnect'] ?? '') !== 'DONE') {
            throw new RuntimeException('SSLCommerz did not accept the request: '.($answer['APIConnect'] ?? 'no answer'));
        }

        return $answer;
    }

    private function store(): array
    {
        return [
            'store_id' => config('services.sslcommerz.store_id'),
            'store_passwd' => config('services.sslcommerz.store_password'),
        ];
    }

    private function url(string $path): string
    {
        return config('services.sslcommerz.url').$path;
    }

    private function taka(int $poisha): string
    {
        return number_format($poisha / 100, 2, '.', '');
    }
}