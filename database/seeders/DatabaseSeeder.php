<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $phone = env('ADMIN_PHONE');
        $password = env('ADMIN_PASSWORD');

        if (! $phone || ! $password) {
            throw new RuntimeException('Set ADMIN_PHONE and ADMIN_PASSWORD in the .env file first.');
        }

        $admin = User::firstOrNew(['phone' => $phone]);
        $admin->name = 'Admin';
        $admin->password = $password;
        $admin->role = 'admin';
        $admin->status = 'active';
        $admin->save();

        $specialties = ['Medicine', 'Cardiology', 'Dermatology', 'Gynecology', 'Pediatrics', 'Orthopedics', 'ENT', 'Psychiatry'];

        foreach ($specialties as $name) {
            DB::table('specialties')->updateOrInsert(['name_en' => $name], [
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }
        $this->call(SymptomSeeder::class);
        $this->call(MedicineSeeder::class);
    }

}