<?php

namespace App\Services;

use App\Models\PatientProfile;
use App\Models\Specialty;
use App\Models\Symptom;

class SymptomMatcher
{
    private const CHILD_AGE = 12;

    /** Suggests specialties. It never gives a diagnosis. */
    public function match(array $symptomIds, PatientProfile $patient): array
    {
        $symptoms = Symptom::with('specialties')->findMany($symptomIds);

        // One emergency symptom stops the normal booking path.
        $emergencies = $symptoms->where('is_emergency', true);
        if ($emergencies->isNotEmpty()) {
            return [
                'emergency' => true,
                'symptoms' => $emergencies->pluck('name_en')->values(),
                'suggestions' => [],
            ];
        }

        // Add the weights of all selected symptoms for each specialty.
        $scores = [];
        $best = 0;
        foreach ($symptoms as $symptom) {
            $best += $symptom->specialties->max('pivot.weight') ?? 0;
            foreach ($symptom->specialties as $specialty) {
                $scores[$specialty->id]['name'] = $specialty->name_en;
                $scores[$specialty->id]['score'] = ($scores[$specialty->id]['score'] ?? 0) + $specialty->pivot->weight;
            }
        }

        $suggestions = collect($scores)
            ->map(fn (array $item, int $id) => [
                'id' => $id,
                'name' => $item['name'],
                'match' => (int) round($item['score'] * 100 / max($best, 1)),
                'reason' => 'Based on the selected symptoms',
            ])
            ->sortByDesc('match')
            ->take(3)
            ->values();

        // Children see a child specialist first.
        if ($patient->date_of_birth->age < self::CHILD_AGE) {
            $suggestions = $this->putFirst($suggestions, 'Pediatrics', 'The patient is under '.self::CHILD_AGE);
        } elseif ($suggestions->isEmpty()) {
            $suggestions = $this->putFirst($suggestions, 'Medicine', 'General advice is a good first step');
        }

        return ['emergency' => false, 'symptoms' => [], 'suggestions' => $suggestions->all()];
    }

    private function putFirst($suggestions, string $name, string $reason)
    {
        $specialty = Specialty::where('name_en', $name)->first();
        if (! $specialty) {
            return $suggestions;
        }

        return $suggestions->reject(fn (array $item) => $item['id'] === $specialty->id)
            ->prepend(['id' => $specialty->id, 'name' => $name, 'match' => null, 'reason' => $reason])
            ->take(3)
            ->values();
    }
}