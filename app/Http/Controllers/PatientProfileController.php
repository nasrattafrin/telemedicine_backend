<?php

namespace App\Http\Controllers;

use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PatientProfileController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        // The account owner comes first, then the other members by name.
        $profiles = $request->user()->patientProfiles()
            ->orderByRaw("relation = 'self' desc")
            ->orderBy('name')
            ->get();

        return response()->json(['data' => $profiles]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate($this->rules() + [
            'relation' => ['required', 'in:parent,child,spouse,other'],
        ]);

        $profile = $request->user()->patientProfiles()->create($data);

        return response()->json(['data' => $profile], 201);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        // A profile of another account is not found here, so the result is 404.
        $profile = $request->user()->patientProfiles()->findOrFail($id);

        $rules = $this->rules();
        if ($profile->relation !== 'self') {
            $rules['relation'] = ['required', 'in:parent,child,spouse,other'];
        }

        $profile->update($request->validate($rules));

        return response()->json(['data' => $profile]);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $profile = $request->user()->patientProfiles()->findOrFail($id);

        abort_if($profile->relation === 'self', 409, 'You cannot delete your own profile.');

        try {
            $profile->delete();
        } catch (QueryException $exception) {
            // The foreign keys stop the delete when medical data exists.
            if ($exception->getCode() !== '23000') {
                throw $exception;
            }
            abort(409, 'This member has medical records and cannot be deleted.');
        }

        return response()->json(['message' => 'Member deleted.']);
    }

    private function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'date_of_birth' => ['required', 'date', 'before_or_equal:today'],
            'gender' => ['required', 'in:male,female,other'],
            'blood_group' => ['nullable', 'in:A+,A-,B+,B-,AB+,AB-,O+,O-'],
        ];
    }
}