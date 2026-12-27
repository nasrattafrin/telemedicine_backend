<?php

namespace Database\Seeders;

use App\Models\Specialty;
use App\Models\Symptom;
use Illuminate\Database\Seeder;

class SymptomSeeder extends Seeder
{
    // Sample rules for the demo. A doctor must review them before real use.
    private const RULES = [
        'Fever' => ['Medicine' => 3, 'Pediatrics' => 1],
        'Cough' => ['Medicine' => 3, 'ENT' => 1],
        'Headache' => ['Medicine' => 3],
        'Stomach pain' => ['Medicine' => 4],
        'Skin rash' => ['Dermatology' => 5, 'Medicine' => 1],
        'Itching' => ['Dermatology' => 4],
        'Sore throat' => ['ENT' => 4, 'Medicine' => 2],
        'Ear pain' => ['ENT' => 5],
        'Back pain' => ['Orthopedics' => 4, 'Medicine' => 1],
        'Joint pain' => ['Orthopedics' => 4, 'Medicine' => 2],
        'Fast heartbeat' => ['Cardiology' => 4, 'Medicine' => 2],
        'High blood pressure' => ['Cardiology' => 3, 'Medicine' => 3],
        'Irregular periods' => ['Gynecology' => 5],
        'Low mood' => ['Psychiatry' => 4],
        'Trouble sleeping' => ['Psychiatry' => 3, 'Medicine' => 1],
    ];

    private const EMERGENCIES = [
        'Severe chest pain',
        'Serious trouble breathing',
        'Fainting',
        'Heavy bleeding',
        'Sudden weakness on one side',
    ];

    public function run(): void
    {
        foreach (self::RULES as $name => $weights) {
            $symptom = Symptom::updateOrCreate(['name_en' => $name], ['is_emergency' => false]);

            $links = [];
            foreach ($weights as $specialty => $weight) {
                $id = Specialty::firstOrCreate(['name_en' => $specialty])->id;
                $links[$id] = ['weight' => $weight];
            }
            $symptom->specialties()->sync($links);
        }

        foreach (self::EMERGENCIES as $name) {
            Symptom::updateOrCreate(['name_en' => $name], ['is_emergency' => true]);
        }
    }
}