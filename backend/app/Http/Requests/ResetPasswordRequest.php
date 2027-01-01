<?php

namespace App\Http\Requests;

use App\Rules\NewPassword;

class ResetPasswordRequest extends CheckResetCodeRequest
{
    /**
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        return [
            ...parent::rules(),
            'password' => NewPassword::rules(),
        ];
    }
}
