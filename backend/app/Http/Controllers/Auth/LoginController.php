<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\LoginRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\EmailVerification;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Laravel\Sanctum\PersonalAccessToken;

class LoginController extends Controller
{
    private const MAX_FAILED_ATTEMPTS = 5;

    public function __construct(private readonly EmailVerification $verification) {}

    /**
     * Log a parent in on one device and return its token.
     */
    public function __invoke(LoginRequest $request): JsonResponse
    {
        $email = $request->validated('email');
        $attempts = 'login:'.sha1($email.'|'.$request->ip());

        if (RateLimiter::tooManyAttempts($attempts, self::MAX_FAILED_ATTEMPTS)) {
            throw new ThrottleRequestsException(
                headers: ['Retry-After' => RateLimiter::availableIn($attempts)],
            );
        }

        $user = User::firstWhere('email', $email);

        if (! $this->passwordMatches($user, $request->validated('password'))) {
            RateLimiter::hit($attempts);

            return response()->json([
                'code' => 'invalid_credentials',
                'message' => __('auth.failed'),
            ], 401);
        }

        $this->ensureCanLogIn($user);

        RateLimiter::clear($attempts);

        return response()->json([
            'token' => $this->issueToken($user, $request->validated('device_id')),
            'user' => UserResource::make($user),
        ]);
    }

    /**
     * An unknown email costs one hash too, so the response time doesn't show
     * which emails have an account.
     */
    private function passwordMatches(?User $user, string $password): bool
    {
        if ($user === null) {
            Hash::make('no account');

            return false;
        }

        return Hash::check($password, $user->password);
    }

    /**
     * The one place that refuses a log-in because of the account's status, with
     * 403 and its own code. Phase 1.8 adds deactivated accounts.
     *
     * An unverified account gets a new code by email, for the code screen that
     * the app then opens.
     */
    private function ensureCanLogIn(User $user): void
    {
        if (! $user->hasVerifiedEmail()) {
            $this->verification->sendIfAllowed($user);

            abort(response()->json([
                'code' => 'email_unverified',
                'message' => __('auth.email_unverified'),
            ], 403));
        }
    }

    /**
     * One token per device: the device's older tokens end, whichever account
     * they belong to.
     */
    private function issueToken(User $user, string $deviceId): string
    {
        return DB::transaction(function () use ($user, $deviceId) {
            PersonalAccessToken::where('name', $deviceId)->delete();

            return $user->createToken($deviceId)->plainTextToken;
        });
    }
}
