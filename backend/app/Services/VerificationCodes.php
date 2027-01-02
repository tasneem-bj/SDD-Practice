<?php

namespace App\Services;

use App\Mail\CodeEmail;
use App\Mail\ResetPasswordCode;
use App\Mail\VerifyEmailCode;
use App\Models\User;
use App\Models\VerificationCode;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;
use Symfony\Component\Mailer\Exception\TransportExceptionInterface;
use UnexpectedValueException;

/**
 * The rules of the 6-digit codes sent by email, the same for every purpose (see
 * the constants of VerificationCode). A code only works for its own purpose.
 */
class VerificationCodes
{
    private const CODE_MINUTES = 10;

    private const MAX_WRONG_ATTEMPTS = 5;

    private const CODES_PER_HOUR = 5;

    /**
     * Count one code for this address: at most one per minute and 5 per hour
     * for each purpose, whether the address has an account or not.
     *
     * @return int the seconds to wait, or 0 when a code may be sent now
     */
    public function reserve(string $purpose, string $email): int
    {
        [$minute, $hour] = $this->limits($purpose, $email);

        if (RateLimiter::hit($minute, 60) > 1) {
            return max(1, RateLimiter::availableIn($minute));
        }

        if (RateLimiter::hit($hour, 3600) > self::CODES_PER_HOUR) {
            return max(1, RateLimiter::availableIn($hour));
        }

        return 0;
    }

    /**
     * Email a new code, which replaces the older one. Call reserve() first.
     *
     * @return bool whether the email service took the email
     */
    public function send(string $purpose, User $user): bool
    {
        $code = Str::padLeft((string) random_int(0, 999_999), 6, '0');

        try {
            Mail::to($user->email)->send($this->email($purpose, $code));
        } catch (TransportExceptionInterface $e) {
            // Only the message: a stack trace can hold the code.
            Log::error('A verification code could not be emailed.', ['error' => $e->getMessage()]);
            $this->release($purpose, $user->email);

            return false;
        }

        VerificationCode::updateOrCreate(
            ['user_id' => $user->id, 'purpose' => $purpose],
            [
                'code_hash' => Hash::make($code),
                'attempts' => 0,
                'expires_at' => now()->addMinutes(self::CODE_MINUTES),
            ],
        );

        return true;
    }

    /**
     * Check a code and count a wrong attempt. A right code still works after
     * this: the caller deletes it when it is used. Inside the caller's
     * transaction, the code stays locked until that transaction ends.
     */
    public function check(string $purpose, User $user, string $code): VerificationResult
    {
        // The lock counts every attempt, also when several arrive together.
        return DB::transaction(function () use ($purpose, $user, $code) {
            $saved = VerificationCode::where('user_id', $user->id)
                ->where('purpose', $purpose)
                ->lockForUpdate()
                ->first();

            if ($saved === null) {
                return VerificationResult::InvalidCode;
            }

            if ($saved->expires_at->isPast() || $saved->attempts >= self::MAX_WRONG_ATTEMPTS) {
                return VerificationResult::ExpiredCode;
            }

            if (! Hash::check($code, $saved->code_hash)) {
                $saved->increment('attempts');

                return $saved->attempts >= self::MAX_WRONG_ATTEMPTS
                    ? VerificationResult::ExpiredCode
                    : VerificationResult::InvalidCode;
            }

            return VerificationResult::RightCode;
        });
    }

    private function email(string $purpose, string $code): CodeEmail
    {
        return match ($purpose) {
            VerificationCode::VERIFY_EMAIL => new VerifyEmailCode($code, self::CODE_MINUTES),
            VerificationCode::RESET_PASSWORD => new ResetPasswordCode($code, self::CODE_MINUTES),
            default => throw new UnexpectedValueException("No email for the purpose {$purpose}."),
        };
    }

    /**
     * An email that wasn't sent doesn't count towards the limits.
     */
    private function release(string $purpose, string $email): void
    {
        [$minute, $hour] = $this->limits($purpose, $email);

        RateLimiter::clear($minute);
        RateLimiter::decrement($hour, 3600);
    }

    /**
     * @return array{string, string}
     */
    private function limits(string $purpose, string $email): array
    {
        $key = "verification-code:{$purpose}:".sha1($email);

        return ["{$key}:minute", "{$key}:hour"];
    }
}
