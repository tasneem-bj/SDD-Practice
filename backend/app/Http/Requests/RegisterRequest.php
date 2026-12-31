<?php

namespace App\Http\Requests;

use App\Models\User;
use Closure;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class RegisterRequest extends FormRequest
{
    /**
     * bcrypt ignores everything after this many bytes.
     */
    private const PASSWORD_MAX_BYTES = 72;

    /**
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['bail', 'required', 'string', 'max:255', 'email:rfc,filter', Rule::unique(User::class)],
            'password' => ['bail', 'required', 'string', 'min:8', $this->fitsInBcrypt(...)],
        ];
    }

    protected function prepareForValidation(): void
    {
        if (is_string($this->input('email'))) {
            $this->merge(['email' => Str::lower($this->input('email'))]);
        }
    }

    /**
     * The "max" rule counts characters, but an Arabic letter takes 2 bytes.
     */
    private function fitsInBcrypt(string $attribute, string $value, Closure $fail): void
    {
        if (strlen($value) > self::PASSWORD_MAX_BYTES) {
            $fail(__('validation.custom.password.max_bytes'));
        }
    }
}
