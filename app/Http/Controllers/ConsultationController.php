<?php

namespace App\Http\Controllers;

use App\Models\Appointment;
use App\Models\Message;
use App\Services\BookingService;
use App\Services\ConsultationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ConsultationController extends Controller
{
    public function __construct(private ConsultationService $service, private BookingService $booking) {}

    public function join(Request $request, int $id): JsonResponse
    {
        $appointment = $this->service->find($request->user(), $id);
        $consultation = $this->service->join($appointment, $request->user());
        $data = $this->booking->present($appointment->fresh());

        // Only the doctor gets the medical part.
        if ($request->user()->role === 'doctor') {
            $data['allergies'] = $appointment->patient->allergies()->get(['id', 'substance', 'reaction']);
            $data['notes'] = $consultation->only(['notes', 'diagnosis', 'advice']);
        }

        return response()->json(['data' => $data]);
    }

    public function sync(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'peer' => ['required', 'string', 'max:64'],
            'mode' => ['required', 'in:video,audio,chat'],
            'after' => ['required', 'integer', 'min:0'],
            'signal' => ['nullable', 'array:id,to,type,sdp'],
            'signal.id' => ['required_with:signal', 'string', 'max:64'],
            'signal.to' => ['required_with:signal', 'string', 'max:64'],
            'signal.type' => ['required_with:signal', 'in:offer,answer'],
            'signal.sdp' => ['required_with:signal', 'string', 'max:30000'],
        ]);
        $appointment = $this->service->find($request->user(), $id);

        return response()->json(['data' => $this->service->sync($appointment, $request->user(), $data)]);
    }

    public function sendMessage(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'body' => ['nullable', 'required_without:file', 'string', 'max:2000'],
            'file' => ['nullable', 'file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
        ]);
        $appointment = $this->service->find($request->user(), $id);
        $open = $appointment->status === 'in_progress'
            || ($appointment->status === 'confirmed' && $appointment->consultation);
        abort_unless($open, 409, 'This chat is closed.');

        $appointment->messages()->create([
            'sender_id' => $request->user()->id,
            'body' => $data['body'] ?? null,
            'attachment_path' => $request->file('file')?->store("visit-files/{$appointment->id}", 'local'),
        ]);

        return response()->json(['message' => 'Sent.'], 201);
    }

    public function messageFile(Request $request, Message $message): StreamedResponse
    {
        $this->service->find($request->user(), $message->appointment_id);
        abort_if($message->attachment_path === null, 404);

        return Storage::disk('local')->response($message->attachment_path);
    }

    public function saveNotes(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'diagnosis' => ['required', 'string', 'max:2000'],
            'notes' => ['nullable', 'string', 'max:5000'],
            'advice' => ['nullable', 'string', 'max:2000'],
        ]);
        $appointment = $this->service->find($request->user(), $id);
        abort_unless($appointment->status === 'in_progress', 409, 'Notes can be changed only during the visit.');
        $appointment->consultation->update($data);

        return response()->json(['message' => 'Saved.']);
    }

    public function complete(Request $request, int $id): JsonResponse
    {
        $this->service->complete($this->service->find($request->user(), $id), $request->user());

        return response()->json(['message' => 'Visit completed.']);
    }

    public function patientAbsent(Request $request, int $id): JsonResponse
    {
        $this->service->markPatientAbsent($this->service->find($request->user(), $id), $request->user());

        return response()->json(['message' => 'Saved.']);
    }
}