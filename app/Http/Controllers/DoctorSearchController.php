<?php

namespace App\Http\Controllers;

use App\Models\DoctorProfile;
use App\Models\Symptom;
use App\Services\SymptomMatcher;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DoctorSearchController extends Controller
{
    public function symptoms(): JsonResponse
    {
        return response()->json([
            'data' => Symptom::orderBy('name_en')->get(['id', 'name_en', 'name_bn', 'is_emergency']),
        ]);
    }

    public function match(Request $request, SymptomMatcher $matcher): JsonResponse
    {
        $data = $request->validate([
            'patient_profile_id' => ['required', 'integer'],
            'symptom_ids' => ['required', 'array', 'between:1,5'],
            'symptom_ids.*' => ['distinct', 'exists:symptoms,id'],
        ]);

        $patient = $request->user()->patientProfiles()->findOrFail($data['patient_profile_id']);

        return response()->json(['data' => $matcher->match($data['symptom_ids'], $patient)]);
    }

    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['nullable', 'string', 'max:100'],
            'specialty_id' => ['nullable', 'integer'],
            'language' => ['nullable', 'in:Bangla,English,Hindi'],
            'gender' => ['nullable', 'in:male,female,other'],
            'max_fee' => ['nullable', 'integer', 'min:0', 'max:100000'],
        ]);

        // Only verified doctors with an active account are shown.
        $doctors = DoctorProfile::with(['user', 'specialties'])
            ->where('verification_status', 'approved')
            ->whereHas('user', fn ($query) => $query->where('status', 'active')
                ->when($data['name'] ?? null, fn ($query, $name) => $query->where('name', 'like', "%{$name}%")))
            ->when($data['specialty_id'] ?? null, fn ($query, $id) => $query
                ->whereHas('specialties', fn ($query) => $query->where('specialties.id', $id)))
            ->when($data['language'] ?? null, fn ($query, $language) => $query->whereJsonContains('languages', $language))
            ->when($data['gender'] ?? null, fn ($query, $gender) => $query->where('gender', $gender))
            ->when($data['max_fee'] ?? null, fn ($query, $fee) => $query->where('fee', '<=', $fee * 100))
            ->withMin(['slots as next_slot' => fn ($query) => $query
                ->where('status', 'open')->where('starts_at', '>', now()->addMinutes(15))], 'starts_at')
            ->withCasts(['next_slot' => 'datetime'])
            // The doctor who is free soonest comes first.
            ->orderByRaw('next_slot is null')
            ->orderBy('next_slot')
            ->orderBy('id')
            ->paginate(10);

        return response()->json([
            'data' => $doctors->getCollection()->map(fn (DoctorProfile $doctor) => [
                'id' => $doctor->id,
                'name' => $doctor->user->name,
                'qualifications' => $doctor->qualifications,
                'specialties' => $doctor->specialties->pluck('name_en'),
                'languages' => $doctor->languages,
                'experience_years' => $doctor->experience_years,
                'fee_bdt' => intdiv($doctor->fee, 100),
                'followup_days' => $doctor->followup_days,
                'next_slot' => $doctor->next_slot?->toIso8601String(),
            ]),
            'page' => $doctors->currentPage(),
            'last_page' => $doctors->lastPage(),
            'total' => $doctors->total(),
        ]);
    }
}