<?php

namespace App\Services\Payments;

use App\Models\Appointment;
use App\Models\Payment;
use App\Models\Refund;
use App\Models\User;
use App\Services\BookingService;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use Throwable;

class PaymentService
{
    private const MIN_MINUTES_TO_PAY = 5;

    public function __construct(private BookingService $booking) {}

    public function start(Appointment $appointment): string
    {
        // An earlier try may already be paid. This stops a second charge.
        $appointment->payments()->where('status', 'initiated')->get()->each(fn (Payment $payment) => $this->settle($payment));

        $payment = DB::transaction(function () use ($appointment) {
            [$appointment, $slot] = $this->booking->lock($appointment);

            abort_if($appointment->status === 'confirmed', 409, 'This appointment is already paid.');
            abort_unless(
                $appointment->status === 'pending_payment' && $slot->held_until > now(),
                409,
                'The payment time is over. Please book again.'
            );

            // The first try always gets at least 5 minutes. Later tries do not.
            $enough = now()->addMinutes(self::MIN_MINUTES_TO_PAY);
            if ($slot->held_until < $enough && ! $appointment->payments()->exists()) {
                $slot->update(['held_until' => $enough]);
            }

            return $appointment->payments()->create([
                'gateway' => config('services.payment_gateway'),
                'transaction_id' => 'TM'.Str::ulid(),
                'amount' => $appointment->fee_snapshot,
            ]);
        }, 3);

        try {
            return $this->gateway($payment->gateway)->start($payment);
        } catch (Throwable $error) {
            report($error);
            $payment->update(['status' => 'failed']);
            abort(409, 'The payment page could not be opened. Please try again.');
        }
    }

    /** Checks one payment with the gateway. It is safe to call this many times. */
    public function settle(Payment $payment): Payment
    {
        if ($payment->status === 'paid') {
            return $payment;
        }

        $result = $this->gateway($payment->gateway)->check($payment);

        return DB::transaction(function () use ($payment, $result) {
            [$appointment, $slot] = $this->booking->lock($payment->appointment()->firstOrFail());
            $payment = Payment::lockForUpdate()->findOrFail($payment->id);

            if ($payment->status === 'paid' || $result['status'] === 'pending') {
                return $payment;
            }
            if ($result['status'] === 'failed') {
                $payment->update(['status' => 'failed']);

                return $payment;
            }
            if ($result['amount'] !== $payment->amount) {
                Log::critical('Payment amount does not match', ['payment_id' => $payment->id]);
                $payment->update(['status' => 'failed', 'gateway_response' => $result['details']]);

                return $payment;
            }

            $payment->update([
                'status' => 'paid',
                'verified_at' => now(),
                'gateway_response' => $result['details'],
            ]);

            $waiting = $appointment->status === 'pending_payment' && $slot->status === 'held';

            if ($waiting && $result['safe']) {
                $this->booking->moveTo($appointment, 'confirmed', null, 'Payment received');
                $slot->update(['status' => 'booked', 'held_until' => null]);
            } elseif ($waiting) {
                $this->booking->moveTo($appointment, 'cancelled', null, 'The gateway marked this payment as risky');
                $slot->update(['status' => 'open', 'held_until' => null]);
                $payment->requestRefund(100, 'Risky payment');
            } else {
                // Late or double payment. The slot may belong to someone else now.
                $payment->requestRefund(100, 'Payment came after the booking was closed or already paid');
            }

            return $payment;
        }, 3);
    }

    /** Finds payments of patients who closed the browser too early. */
    public function checkOpenPayments(): int
    {
        $payments = Payment::where('status', 'initiated')->where('created_at', '<', now()->subMinutes(2))->get();

        foreach ($payments as $payment) {
            try {
                $payment = $this->settle($payment);
                if ($payment->status === 'initiated' && $payment->created_at < now()->subDay()) {
                    $payment->update(['status' => 'failed']);
                }
            } catch (Throwable $error) {
                report($error);
            }
        }

        return $payments->count();
    }

    /** Returns an error message, or null when the refund is done. */
    public function processRefund(int $refundId, string $method, User $admin): ?string
    {
        return DB::transaction(function () use ($refundId, $method, $admin) {
            // The lock stops two admins from sending the same refund.
            $refund = Refund::with('payment')->lockForUpdate()->findOrFail($refundId);
            abort_if($refund->status === 'processed', 409, 'This refund is already done.');

            $result = ['ok' => true, 'message' => ''];
            if ($method === 'gateway') {
                try {
                    $result = $this->gateway($refund->payment->gateway)->refund($refund);
                } catch (Throwable $error) {
                    report($error);
                    $result = ['ok' => false, 'message' => 'The gateway did not answer. Check its panel before you mark this as paid.'];
                }
            }

            $refund->update([
                'status' => $result['ok'] ? 'processed' : 'failed',
                'processed_by' => $admin->id,
            ]);

            return $result['ok'] ? null : $result['message'];
        });
    }

    private function gateway(string $name): PaymentGateway
    {
        return match ($name) {
            'sslcommerz' => app(SslCommerzGateway::class),
            'demo' => app(DemoGateway::class),
        };
    }
}