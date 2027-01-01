<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\ResendCodeRequest;
use App\Models\User;
use App\Services\EmailVerification;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class ResendCodeController extends Controller
{
    /**
     * Email a new code. An unknown or already verified email gets the same
     * answer and the same limits, so the answer doesn't show who has an account.
     */
    public function __invoke(ResendCodeRequest $request, EmailVerification $verification): Response|JsonResponse
    {
        $email = $request->validated('email');
        $wait = $verification->reserve($email);

        if ($wait > 0) {
            throw new ThrottleRequestsException(headers: ['Retry-After' => $wait]);
        }

        $user = User::firstWhere('email', $email);

        if ($user !== null && ! $user->hasVerifiedEmail() && ! $verification->send($user)) {
            return response()->json([
                'code' => 'email_not_sent',
                'message' => __('auth.email_not_sent'),
            ], 503);
        }

        return response()->noContent();
    }
}
