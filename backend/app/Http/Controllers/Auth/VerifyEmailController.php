<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\VerifyEmailRequest;
use App\Services\EmailVerification;
use App\Services\VerificationResult;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class VerifyEmailController extends Controller
{
    /**
     * Verify an account with the code from the email. It returns no token: the
     * app logs in separately.
     */
    public function __invoke(VerifyEmailRequest $request, EmailVerification $verification): Response|JsonResponse
    {
        $result = $verification->verify($request->validated('email'), $request->validated('code'));

        return match ($result) {
            VerificationResult::Verified => response()->noContent(),
            VerificationResult::InvalidCode => $this->refuse('invalid_code'),
            VerificationResult::ExpiredCode => $this->refuse('expired_code'),
        };
    }

    private function refuse(string $code): JsonResponse
    {
        return response()->json(['code' => $code, 'message' => __("auth.{$code}")], 400);
    }
}
