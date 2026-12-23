<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Report extends Model
{
    protected $guarded = [];

    protected $hidden = ['firebase_uid', 'content_hash'];

    /** One person can't flag a site alone: this counts different users. */
    public static function isDomainFlagged(string $domain): bool
    {
        return static::where('domain', $domain)->distinct()->count('firebase_uid')
            >= config('verify.report_threshold');
    }
}
