<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\ResetPasswordRequest;
use App\Services\PasswordReset;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class ResetPasswordController extends Controller
{
    use AnswersCodes;

    /**
     * Change the password with the code from the email. It returns no token:
     * the parent logs in with the new password.
     */
    public function __invoke(ResetPasswordRequest $request, PasswordReset $reset): Response|JsonResponse
    {
        return $this->answer($reset->reset(
            $request->validated('email'),
            $request->validated('code'),
            $request->validated('password'),
        ));
    }
}
