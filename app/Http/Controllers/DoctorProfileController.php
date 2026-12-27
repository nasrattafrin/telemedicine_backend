<?php

namespace App\Http\Controllers;

use App\Models\DoctorProfile;
use App\Models\Specialty;
use App\Services\DoctorVerificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Validation\Rule;

class DoctorProfileController extends Controller
{
    public function __construct(private DoctorVerificationService $service) {}

    public function specialties(): JsonResponse
    {
        return response()->json(['data' => Specialty::orderBy('name_en')->get(['id', 'name_en', 'name_bn'])]);
    }

    public function show(Request $request): JsonResponse
    {
        return $this->profile($request);
    }

    public function update(Request $request): JsonResponse
    {
        $doctor = $this->doctor($request);

        $data = $request->validate([
            'bmdc_no' => ['required', 'string', 'max:50', Rule::unique('doctor_profiles')->ignore($doctor->id)],
            'gender' => ['required', 'in:male,female,other'],
            'qualifications' => ['required', 'string', 'max:1000'],
            'languages' => ['required', 'array', 'min:1'],
            'languages.*' => ['distinct', 'in:Bangla,English,Hindi'],
            'experience_years' => ['required', 'integer', 'between:0,60'],
            'fee_bdt' => ['required', 'integer', 'between:100,5000'],
            'followup_days' => ['required', 'integer', 'between:0,30'],
            'specialty_ids' => ['required', 'array', 'between:1,3'],
            'specialty_ids.*' => ['distinct', 'exists:specialties,id'],
        ]);

        $fields = Arr::except($data, ['fee_bdt', 'specialty_ids']);
        $fields['fee'] = $data['fee_bdt'] * 100;

        $this->service->updateProfile($doctor, $fields, $data['specialty_ids']);

        return $this->profile($request);
    }

    public function upload(Request $request): JsonResponse
    {
        $data = $request->validate([
            'type' => ['required', Rule::in(array_keys(DoctorVerificationService::DOCUMENTS))],
            'file' => ['required', 'file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
        ]);

        $this->service->replaceDocument($this->doctor($request), $data['type'], $data['file']);

        return $this->profile($request);
    }

    public function submit(Request $request): JsonResponse
    {
        $this->service->submitAgain($this->doctor($request));

        return $this->profile($request);
    }

    private function doctor(Request $request): DoctorProfile
    {
        return $request->user()->doctorProfile()->firstOrFail();
    }

    private function profile(Request $request): JsonResponse
    {
        return response()->json(['data' => $this->service->present($this->doctor($request))]);
    }
}