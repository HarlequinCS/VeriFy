<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** The outcome of one check, without the text that was checked. */
class Scan extends Model
{
    protected $guarded = [];

    protected $casts = ['score' => 'integer', 'partial' => 'boolean', 'was_correct' => 'boolean'];
}
