<?php

namespace App\Services;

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

/**
 * The one place that sends and checks the codes that verify an email address.
 */
class EmailVerification
{
    private const CODE_MINUTES = 10;

    private const MAX_WRONG_ATTEMPTS = 5;

    private const CODES_PER_HOUR = 5;

    /**
     * Send a new code, unless the limits refuse it. It never throws because of
     * the email service: sign-up and log-in answer as usual without the email.
     */
    public function sendIfAllowed(User $user): void
    {
        if ($this->reserve($user->email) === 0) {
            $this->send($user);
        }
    }

    /**
     * Count one code for this address: at most one per minute and 5 per hour,
     * whether the address has an account or not.
     *
     * @return int the seconds to wait, or 0 when a code may be sent now
     */
    public function reserve(string $email): int
    {
        [$minute, $hour] = $this->limits($email);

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
    public function send(User $user): bool
    {
        $code = Str::padLeft((string) random_int(0, 999_999), 6, '0');

        try {
            Mail::to($user->email)->send(new VerifyEmailCode($code, self::CODE_MINUTES));
        } catch (TransportExceptionInterface $e) {
            // Only the message: a stack trace can hold the code.
            Log::error('A verification code could not be emailed.', ['error' => $e->getMessage()]);
            $this->release($user->email);

            return false;
        }

        VerificationCode::updateOrCreate(
            ['user_id' => $user->id, 'purpose' => VerificationCode::VERIFY_EMAIL],
            [
                'code_hash' => Hash::make($code),
                'attempts' => 0,
                'expires_at' => now()->addMinutes(self::CODE_MINUTES),
            ],
        );

        return true;
    }

    /**
     * Check a code and mark the account as verified when it is right. An
     * unknown or already verified email gets the same answer as a wrong code.
     */
    public function verify(string $email, string $code): VerificationResult
    {
        // The lock counts every attempt, also when several arrive together.
        return DB::transaction(function () use ($email, $code) {
            $user = User::firstWhere('email', $email);

            if ($user === null || $user->hasVerifiedEmail()) {
                return VerificationResult::InvalidCode;
            }

            $saved = VerificationCode::where('user_id', $user->id)
                ->where('purpose', VerificationCode::VERIFY_EMAIL)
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

            $user->markEmailAsVerified();
            $saved->delete();

            return VerificationResult::Verified;
        });
    }

    /**
     * An email that wasn't sent doesn't count towards the limits.
     */
    private function release(string $email): void
    {
        [$minute, $hour] = $this->limits($email);

        RateLimiter::clear($minute);
        RateLimiter::decrement($hour, 3600);
    }

    /**
     * @return array{string, string}
     */
    private function limits(string $email): array
    {
        $address = sha1($email);

        return ["verification-code:minute:{$address}", "verification-code:hour:{$address}"];
    }
}
