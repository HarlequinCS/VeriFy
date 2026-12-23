<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ScamPattern extends Model
{
    protected $guarded = [];

    protected $casts = ['weight' => 'integer'];
}
