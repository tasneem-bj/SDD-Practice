<?php

namespace App\Http\Requests;

class VerifyEmailRequest extends ResendCodeRequest
{
    /**
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        return [
            ...parent::rules(),
            'code' => ['bail', 'required', 'string', 'digits:6'],
        ];
    }
}
