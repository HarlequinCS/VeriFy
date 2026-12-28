<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Profile extends Model
{
    protected $guarded = [];

    protected $casts = ['quiz_best' => 'integer'];

    protected $attributes = ['avatar' => 'shield'];
}
