<?php

namespace App\Http\Controllers;

use App\Models\Profile;
use App\Models\Report;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ProfileController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        $uid = $request->attributes->get('firebase_uid');

        return $this->respond(Profile::firstOrNew(['firebase_uid' => $uid]));
    }

    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['present', 'nullable', 'string', 'max:50'],
            'avatar' => ['required', Rule::in(config('verify.avatars'))],
        ]);

        return $this->respond(Profile::updateOrCreate(
            ['firebase_uid' => $request->attributes->get('firebase_uid')],
            $data,
        ));
    }

    public function quiz(Request $request): JsonResponse
    {
        $data = $request->validate(['percent' => ['required', 'integer', 'between:0,100']]);
        $profile = Profile::firstOrCreate(['firebase_uid' => $request->attributes->get('firebase_uid')]);
        $profile->update(['quiz_best' => max($profile->quiz_best ?? 0, $data['percent'])]);

        return $this->respond($profile);
    }

    private function respond(Profile $profile): JsonResponse
    {
        return response()->json([
            'name' => $profile->name,
            'avatar' => $profile->avatar,
            'quiz_best' => $profile->quiz_best,
            'reports' => Report::where('firebase_uid', $profile->firebase_uid)->count(),
        ]);
    }
}
