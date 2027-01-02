<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\VerifyEmailRequest;
use App\Services\EmailVerification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class VerifyEmailController extends Controller
{
    use AnswersCodes;

    /**
     * Verify an account with the code from the email. It returns no token: the
     * app logs in separately.
     */
    public function __invoke(VerifyEmailRequest $request, EmailVerification $verification): Response|JsonResponse
    {
        return $this->answer(
            $verification->verify($request->validated('email'), $request->validated('code')),
        );
    }
}
