<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Medicine extends Model
{
    protected $fillable = ['brand_name', 'generic_name', 'strength', 'form'];

    /** "Paracetamol + Caffeine" gives ["paracetamol", "caffeine"]. */
    public function ingredients(): array
    {
        return array_map(fn (string $name) => strtolower(trim($name)), explode('+', $this->generic_name));
    }
}