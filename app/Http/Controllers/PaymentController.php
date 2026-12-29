<?php

namespace App\Http\Controllers;

use App\Models\Appointment;
use App\Models\Payment;
use App\Models\Refund;
use App\Services\BookingService;
use App\Services\Payments\PaymentService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Throwable;

class PaymentController extends Controller
{
    public function __construct(private PaymentService $service) {}

    public function pay(Request $request, BookingService $booking, int $id): JsonResponse
    {
        $booking->expireOverdue();
        $appointment = Appointment::where('booked_by_user_id', $request->user()->id)->findOrFail($id);

        return response()->json(['url' => $this->service->start($appointment)]);
    }

    /** The gateway sends the browser of the patient here. */
    public function return(string $transactionId): RedirectResponse
    {
        $this->trySettle($transactionId);

        return redirect()->away(config('services.frontend_url')."/patient/payment/{$transactionId}", 303);
    }

    /** The gateway server calls this address by itself. */
    public function ipn(Request $request): JsonResponse
    {
        $this->trySettle((string) $request->input('tran_id'));

        return response()->json(['message' => 'Received.']);
    }

    /** The result page calls this. */
    public function check(Request $request, string $transactionId): JsonResponse
    {
        $payment = $this->ownPayment($request, $transactionId);
        $this->trySettle($payment->transaction_id);

        return $this->show($payment);
    }

    public function demo(Request $request, string $transactionId): JsonResponse
    {
        abort_unless(app()->environment('local', 'testing'), 404);

        $data = $request->validate(['result' => ['required', 'in:paid,failed']]);
        $payment = $this->ownPayment($request, $transactionId);
        abort_unless($payment->gateway === 'demo' && $payment->status === 'initiated', 409, 'This payment is closed.');

        $payment->update(['gateway_response' => ['demo_result' => $data['result']]]);
        $this->service->settle($payment);

        return $this->show($payment);
    }

    public function refunds(Request $request): JsonResponse
    {
        $data = $request->validate(['status' => ['required', 'in:requested,processed,failed']]);

        $refunds = Refund::with('payment.appointment.patient.account')
            ->where('status', $data['status'])
            ->orderBy('id', $data['status'] === 'processed' ? 'desc' : 'asc')
            ->limit(100)
            ->get()
            ->map(fn (Refund $refund) => [
                'id' => $refund->id,
                'amount_bdt' => $refund->amount / 100,
                'paid_bdt' => $refund->payment->amount / 100,
                'reason' => $refund->reason,
                'status' => $refund->status,
                'gateway' => $refund->payment->gateway,
                'transaction_id' => $refund->payment->transaction_id,
                'name' => $refund->payment->appointment->patient->account->name,
                'phone' => $refund->payment->appointment->patient->account->phone,
                'created_at' => $refund->created_at,
            ]);

        return response()->json(['data' => $refunds]);
    }

    public function processRefund(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['method' => ['required', 'in:gateway,manual']]);
        $error = $this->service->processRefund($id, $data['method'], $request->user());
        abort_if($error !== null, 409, (string) $error);

        return response()->json(['message' => 'Refund completed.']);
    }

    private function trySettle(string $transactionId): void
    {
        $payment = Payment::where('transaction_id', $transactionId)->first();
        if (! $payment) {
            return;
        }

        try {
            $this->service->settle($payment);
        } catch (Throwable $error) {
            // The payment stays open and can be checked again later.
            report($error);
        }
    }

    private function ownPayment(Request $request, string $transactionId): Payment
    {
        return Payment::where('transaction_id', $transactionId)
            ->whereHas('appointment', fn ($query) => $query->where('booked_by_user_id', $request->user()->id))
            ->firstOrFail();
    }

    private function show(Payment $payment): JsonResponse
    {
        $payment = Payment::with(['appointment', 'refund'])->findOrFail($payment->id);

        return response()->json(['data' => [
            'transaction_id' => $payment->transaction_id,
            'amount_bdt' => $payment->amount / 100,
            'status' => $payment->status,
            'appointment_status' => $payment->appointment->status,
            'refund_bdt' => $payment->refund ? $payment->refund->amount / 100 : null,
        ]]);
    }
}