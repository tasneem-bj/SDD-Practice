<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\CheckResetCodeRequest;
use App\Services\PasswordReset;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class CheckResetCodeController extends Controller
{
    use AnswersCodes;

    /**
     * Check a code before the parent types the new password. The code still
     * works afterwards: ResetPasswordController checks it again and uses it up.
     */
    public function __invoke(CheckResetCodeRequest $request, PasswordReset $reset): Response|JsonResponse
    {
        return $this->answer(
            $reset->check($request->validated('email'), $request->validated('code')),
        );
    }
}
