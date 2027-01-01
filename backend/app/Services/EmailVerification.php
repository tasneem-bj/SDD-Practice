<?php

namespace App\Services;

use App\Models\User;
use App\Models\VerificationCode;
use Illuminate\Support\Facades\DB;

/**
 * Verifies an email address with a code. The rules of the codes themselves are
 * in VerificationCodes.
 */
class EmailVerification
{
    public function __construct(private readonly VerificationCodes $codes) {}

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
     * @return int the seconds to wait, or 0 when a code may be sent now
     */
    public function reserve(string $email): int
    {
        return $this->codes->reserve(VerificationCode::VERIFY_EMAIL, $email);
    }

    /**
     * Email a new code. Call reserve() first.
     *
     * @return bool whether the email service took the email
     */
    public function send(User $user): bool
    {
        return $this->codes->send(VerificationCode::VERIFY_EMAIL, $user);
    }

    /**
     * Check a code and mark the account as verified when it is right. An
     * unknown or already verified email gets the same answer as a wrong code.
     */
    public function verify(string $email, string $code): VerificationResult
    {
        return DB::transaction(function () use ($email, $code) {
            $user = User::firstWhere('email', $email);

            if ($user === null || $user->hasVerifiedEmail()) {
                return VerificationResult::InvalidCode;
            }

            $result = $this->codes->check(VerificationCode::VERIFY_EMAIL, $user, $code);

            if ($result === VerificationResult::RightCode) {
                $user->markEmailAsVerified();
                VerificationCode::where('user_id', $user->id)
                    ->where('purpose', VerificationCode::VERIFY_EMAIL)
                    ->delete();
            }

            return $result;
        });
    }
}
