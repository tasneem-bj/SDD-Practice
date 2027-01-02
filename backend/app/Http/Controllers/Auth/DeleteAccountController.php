<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\DeleteAccountRequest;
use App\Services\AccountDeletion;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\ValidationException;

class DeleteAccountController extends Controller
{
    private const MAX_WRONG_PASSWORDS = 5;

    /**
     * Delete the parent's account when the password is right. Someone holding
     * the unlocked phone has the token, but not the password.
     */
    public function __invoke(DeleteAccountRequest $request, AccountDeletion $deletion): Response
    {
        $user = $request->user();
        $attempts = 'delete-account:'.$user->id;

        if (RateLimiter::tooManyAttempts($attempts, self::MAX_WRONG_PASSWORDS)) {
            throw new ThrottleRequestsException(
                headers: ['Retry-After' => RateLimiter::availableIn($attempts)],
            );
        }

        if (! Hash::check($request->validated('password'), $user->password)) {
            RateLimiter::hit($attempts);

            // Not a 401, which tells the app that the log-in has ended.
            throw ValidationException::withMessages(['password' => __('auth.password')]);
        }

        $deletion->delete($user);
        RateLimiter::clear($attempts);

        return response()->noContent();
    }
}
