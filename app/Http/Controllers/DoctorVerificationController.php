<?php

namespace App\Http\Controllers;

use App\Models\DoctorDocument;
use App\Models\DoctorProfile;
use App\Services\DoctorVerificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class DoctorVerificationController extends Controller
{
    public function __construct(private DoctorVerificationService $service) {}

    public function index(Request $request): JsonResponse
    {
        $data = $request->validate(['status' => ['required', 'in:pending,approved,rejected']]);

        // The doctor who has waited longest comes first.
        $doctors = DoctorProfile::with(['user', 'specialties', 'documents'])
            ->where('verification_status', $data['status'])
            ->oldest('updated_at')
            ->get()
            ->filter(fn (DoctorProfile $doctor) => $data['status'] !== 'pending' || $this->service->isSubmitted($doctor))
            ->map(fn (DoctorProfile $doctor) => $this->service->present($doctor))
            ->values();

        return response()->json(['data' => $doctors]);
    }

    public function reviewDocument(Request $request, DoctorDocument $document): JsonResponse
    {
        $data = $request->validate(['status' => ['required', 'in:approved,rejected']]);
        $this->service->reviewDocument($document->doctor, $document->id, $data['status'], $request->user());

        return response()->json(['message' => 'Document reviewed.']);
    }

    public function approve(DoctorProfile $doctor): JsonResponse
    {
        $this->service->approve($doctor);

        return response()->json(['message' => 'Doctor approved.']);
    }

    public function reject(Request $request, DoctorProfile $doctor): JsonResponse
    {
        $data = $request->validate(['reason' => ['required', 'string', 'min:10', 'max:500']]);
        $this->service->reject($doctor, $data['reason']);

        return response()->json(['message' => 'Doctor rejected.']);
    }

    public function file(DoctorDocument $document): StreamedResponse
    {
        return Storage::disk('local')->response($document->file_path);
    }
}