<?php

namespace Database\Seeders;

use App\Models\Medicine;
use Illuminate\Database\Seeder;

class MedicineSeeder extends Seeder
{
    // Sample list for the demo. Check every line before real use.
    private const LIST = [
        ['Napa', 'Paracetamol', '500 mg', 'Tablet'],
        ['Napa Extra', 'Paracetamol + Caffeine', '500 mg + 65 mg', 'Tablet'],
        ['Ace', 'Paracetamol', '500 mg', 'Tablet'],
        ['Seclo', 'Omeprazole', '20 mg', 'Capsule'],
        ['Losectil', 'Omeprazole', '20 mg', 'Capsule'],
        ['Moxacil', 'Amoxicillin', '500 mg', 'Capsule'],
        ['Fexo', 'Fexofenadine', '120 mg', 'Tablet'],
        ['Monas', 'Montelukast', '10 mg', 'Tablet'],
        ['Comet', 'Metformin', '500 mg', 'Tablet'],
    ];

    public function run(): void
    {
        foreach (self::LIST as [$brand, $generic, $strength, $form]) {
            Medicine::updateOrCreate(
                ['brand_name' => $brand, 'strength' => $strength],
                ['generic_name' => $generic, 'form' => $form]
            );
        }
    }
}