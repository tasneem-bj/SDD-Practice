<?php

namespace App\Rules;

use Closure;

/**
 * The rule for a password that a parent chooses, at sign-up and after a reset.
 */
class NewPassword
{
    private const MIN_CHARACTERS = 8;

    /**
     * bcrypt ignores everything after this many bytes.
     */
    private const MAX_BYTES = 72;

    /**
     * @return array<int, mixed>
     */
    public static function rules(): array
    {
        return ['bail', 'required', 'string', 'min:'.self::MIN_CHARACTERS, self::fitsInBcrypt(...)];
    }

    /**
     * The "max" rule counts characters, but an Arabic letter takes 2 bytes.
     */
    private static function fitsInBcrypt(string $attribute, string $value, Closure $fail): void
    {
        if (strlen($value) > self::MAX_BYTES) {
            $fail(__('validation.custom.password.max_bytes'));
        }
    }
}
