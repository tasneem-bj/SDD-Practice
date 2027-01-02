<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\ForgotPasswordRequest;
use App\Services\PasswordReset;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class ForgotPasswordController extends Controller
{
    /**
     * Email a code for a new password. The app calls it again to resend.
     */
    public function __invoke(ForgotPasswordRequest $request, PasswordReset $reset): Response|JsonResponse
    {
        $user = $reset->accountFor($request->validated('email'));
        $wait = $reset->reserve($user);

        if ($wait > 0) {
            throw new ThrottleRequestsException(headers: ['Retry-After' => $wait]);
        }

        if (! $reset->send($user)) {
            return response()->json([
                'code' => 'email_not_sent',
                'message' => __('auth.email_not_sent'),
            ], 503);
        }

        return response()->noContent();
    }
}
