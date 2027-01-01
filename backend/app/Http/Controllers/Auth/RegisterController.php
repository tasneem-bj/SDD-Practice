<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\EmailVerification;
use Illuminate\Http\JsonResponse;

class RegisterController extends Controller
{
    /**
     * Create a parent's account and email its code. It returns no token: the
     * account must be verified before it can log in.
     */
    public function __invoke(RegisterRequest $request, EmailVerification $verification): JsonResponse
    {
        $user = User::create($request->validated());
        $verification->sendIfAllowed($user);

        return response()->json(['user' => UserResource::make($user)], 201);
    }
}
