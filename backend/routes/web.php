<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

foreach (['/' => 'home', '/privacy' => 'privacy', '/terms' => 'terms', '/delete-account' => 'delete-account'] as $path => $page) {
    Route::get($path, function (Request $request) use ($page) {
        app()->setLocale($request->query('lang') === 'ms' ? 'ms' : 'en');

        return view("pages.{$page}", ['ms' => app()->isLocale('ms')]);
    })->withoutMiddleware('web');
}
