<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AllergyController extends Controller
{
    public function index(Request $request, int $id): JsonResponse
    {
        $patient = $request->user()->patientProfiles()->findOrFail($id);

        return response()->json(['data' => $patient->allergies()->get(['id', 'substance', 'reaction'])]);
    }

    public function store(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'substance' => ['required', 'string', 'max:100'],
            'reaction' => ['nullable', 'string', 'max:255'],
        ]);
        $request->user()->patientProfiles()->findOrFail($id)->allergies()->create($data);

        return $this->index($request, $id);
    }

    public function destroy(Request $request, int $id, int $allergyId): JsonResponse
    {
        $request->user()->patientProfiles()->findOrFail($id)->allergies()->findOrFail($allergyId)->delete();

        return $this->index($request, $id);
    }
}