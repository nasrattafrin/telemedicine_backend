<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function register(Request $request): JsonResponse
    {
        // Admin is not allowed here. Admins are created by the seeder.
        $data = $request->validate([
            'role' => ['required', 'in:patient,doctor'],
            'name' => ['required', 'string', 'max:255'],
            'phone' => ['required', 'regex:/^01[3-9]\d{8}$/', 'unique:users'],
            'email' => ['nullable', 'email', 'max:255', 'unique:users'],
            'password' => ['required', 'confirmed', Password::min(8)],
            'gender' => ['required', 'in:male,female,other'],
            'date_of_birth' => ['required_if:role,patient', 'date', 'before:today'],
            'bmdc_no' => ['required_if:role,doctor', 'string', 'max:50', 'unique:doctor_profiles'],
        ]);

        // If one step fails, nothing is saved.
        $user = DB::transaction(function () use ($data) {
            $user = new User($data);
            $user->role = $data['role'];
            $user->status = 'active';
            $user->save();

            if ($user->role === 'patient') {
                $user->patientProfiles()->create([
                    'name' => $data['name'],
                    'relation' => 'self',
                    'date_of_birth' => $data['date_of_birth'],
                    'gender' => $data['gender'],
                ]);
            } else {
                $user->doctorProfile()->create([
                    'bmdc_no' => $data['bmdc_no'],
                    'gender' => $data['gender'],
                ]);
            }

            return $user;
        });

        return $this->tokenResponse($user, 201);
    }

    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        $user = User::where('phone', $data['phone'])->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            throw ValidationException::withMessages([
                'phone' => 'The phone number or password is incorrect.',
            ]);
        }

        abort_if($user->status !== 'active', 403, 'This account is suspended.');

        return $this->tokenResponse($user);
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json(['user' => $this->userData($request->user())]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Logged out.']);
    }

    private function tokenResponse(User $user, int $status = 200): JsonResponse
    {
        return response()->json([
            'token' => $user->createToken('web')->plainTextToken,
            'user' => $this->userData($user),
        ], $status);
    }

    private function userData(User $user): array
    {
        return $user->only(['id', 'name', 'phone', 'email', 'role']);
    }
}