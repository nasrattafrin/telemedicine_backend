<?php

namespace App\Http\Controllers;

use App\Models\Medicine;
use App\Models\Prescription;
use App\Services\ConsultationService;
use App\Services\PrescriptionService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PrescriptionController extends Controller
{
    public function __construct(private PrescriptionService $service, private ConsultationService $visits) {}

    public function medicines(Request $request): JsonResponse
    {
        $data = $request->validate(['search' => ['required', 'string', 'min:2', 'max:100']]);

        $medicines = Medicine::where('brand_name', 'like', "{$data['search']}%")
            ->orWhere('generic_name', 'like', "%{$data['search']}%")
            ->orderBy('brand_name')->limit(10)
            ->get(['id', 'brand_name', 'generic_name', 'strength', 'form']);

        return response()->json(['data' => $medicines]);
    }

    public function store(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'confirmed' => ['required', 'boolean'],
            'items' => ['required', 'array', 'between:1,15'],
            'items.*.medicine_id' => ['required', 'integer', 'distinct', 'exists:medicines,id'],
            'items.*.dose' => ['required', 'string', 'max:100'],
            'items.*.frequency' => ['required', 'string', 'max:50'],
            'items.*.duration_days' => ['required', 'integer', 'between:1,365'],
            'items.*.instructions' => ['nullable', 'string', 'max:255'],
        ]);
        $appointment = $this->visits->find($request->user(), $id);

        return response()->json([
            'data' => $this->service->issue($appointment, $request->user(), $data['items'], $data['confirmed']),
        ]);
    }

    public function patientIndex(Request $request): JsonResponse
    {
        $prescriptions = Prescription::where('status', 'active')
            ->whereHas('consultation.appointment', fn ($query) => $query->where('booked_by_user_id', $request->user()->id))
            ->with(['items.medicine', 'consultation.appointment.patient', 'consultation.appointment.doctor.user'])
            ->latest('issued_at')->limit(100)->get();

        return response()->json(['data' => $prescriptions->map(fn (Prescription $item) => $this->service->present($item))]);
    }

    public function show(Request $request, Prescription $prescription): JsonResponse
    {
        // Stops with 404 when this user was not a part of the visit.
        $this->visits->find($request->user(), $prescription->consultation->appointment_id);

        return response()->json(['data' => $this->service->present($prescription)]);
    }

    public function verify(string $code): JsonResponse
    {
        $prescription = Prescription::where('verify_code', $code)->firstOrFail();

        return response()->json(['data' => $this->service->presentPublic($prescription)]);
    }
}