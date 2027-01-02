<?php

namespace App\Services;

use App\Models\User;
use App\Models\VerificationCode;
use Illuminate\Support\Facades\DB;

/**
 * Resets a forgotten password with a code. The rules of the codes themselves
 * are in VerificationCodes.
 */
class PasswordReset
{
    public function __construct(private readonly VerificationCodes $codes) {}

    /**
     * The one place that refuses to send a code because of the account, with
     * its own code and message, which the app shows on the email screen. Call
     * it before reserve(), so that a mistyped address doesn't count.
     *
     * Phase 1.8 adds deactivated accounts here, and must also refuse them in
     * reset(): an account can be deactivated after its code was sent.
     */
    public function accountFor(string $email): User
    {
        return User::firstWhere('email', $email) ?? abort(response()->json([
            'code' => 'account_not_found',
            'message' => __('auth.account_not_found'),
        ], 404));
    }

    /**
     * @return int the seconds to wait, or 0 when a code may be sent now
     */
    public function reserve(User $user): int
    {
        return $this->codes->reserve(VerificationCode::RESET_PASSWORD, $user->email);
    }

    /**
     * Email a new code. Call reserve() first.
     *
     * @return bool whether the email service took the email
     */
    public function send(User $user): bool
    {
        return $this->codes->send(VerificationCode::RESET_PASSWORD, $user);
    }

    /**
     * Check a code without using it up.
     */
    public function check(string $email, string $code): VerificationResult
    {
        $user = User::firstWhere('email', $email);

        return $user === null
            ? VerificationResult::InvalidCode
            : $this->codes->check(VerificationCode::RESET_PASSWORD, $user, $code);
    }

    /**
     * Change the password when the code is right. This also logs out every
     * phone, and verifies the account: the code proves who reads its email.
     */
    public function reset(string $email, string $code, string $password): VerificationResult
    {
        return DB::transaction(function () use ($email, $code, $password) {
            $user = User::firstWhere('email', $email);

            if ($user === null) {
                return VerificationResult::InvalidCode;
            }

            $result = $this->codes->check(VerificationCode::RESET_PASSWORD, $user, $code);

            if ($result === VerificationResult::RightCode) {
                $user->forceFill([
                    'password' => $password,
                    'email_verified_at' => $user->email_verified_at ?? now(),
                ])->save();
                $user->tokens()->delete();
                VerificationCode::where('user_id', $user->id)->delete();
            }

            return $result;
        });
    }
}
