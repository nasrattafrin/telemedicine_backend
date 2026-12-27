<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Symptom extends Model
{
    protected $fillable = ['name_en', 'name_bn', 'is_emergency'];

    protected function casts(): array
    {
        return ['is_emergency' => 'boolean'];
    }

    public function specialties(): BelongsToMany
    {
        return $this->belongsToMany(Specialty::class, 'specialty_symptom')->withPivot('weight');
    }
}