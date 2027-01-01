<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * A 6-digit code sent by email. An account has one per purpose at most.
 */
class VerificationCode extends Model
{
    public const VERIFY_EMAIL = 'verify_email';

    public const RESET_PASSWORD = 'reset_password';

    /**
     * @var list<string>
     */
    protected $fillable = [
        'user_id',
        'purpose',
        'code_hash',
        'attempts',
        'expires_at',
    ];

    /**
     * @var list<string>
     */
    protected $hidden = [
        'code_hash',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'attempts' => 'integer',
            'expires_at' => 'datetime',
        ];
    }
}
