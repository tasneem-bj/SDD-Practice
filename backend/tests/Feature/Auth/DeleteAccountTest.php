<?php

use App\Models\User;
use App\Models\VerificationCode;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\PersonalAccessToken;

const DELETED_EMAIL = 'salma@example.com';
const RIGHT_PASSWORD = 'right-password';

beforeEach(function () {
    Mail::fake();
    $this->freezeSecond();

    $this->addCodes = function (User $user) {
        foreach ([VerificationCode::VERIFY_EMAIL, VerificationCode::RESET_PASSWORD] as $purpose) {
            VerificationCode::create([
                'user_id' => $user->id,
                'purpose' => $purpose,
                'code_hash' => 'hash',
                'expires_at' => now()->addMinutes(10),
            ]);
        }
    };

    $this->user = User::factory()->create(['email' => DELETED_EMAIL, 'password' => RIGHT_PASSWORD]);
    $this->token = $this->user->createToken('phone')->plainTextToken;

    $this->deleteAccount = function (mixed $password = RIGHT_PASSWORD, ?string $token = null) {
        // Without this, Laravel remembers the user from the request before.
        $this->app['auth']->forgetGuards();

        return $this->withToken($token ?? $this->token)
            ->postJson('/api/v1/account/delete', ['password' => $password]);
    };
});

function assertWrongPassword($response): void
{
    $response->assertUnprocessable()->assertJsonPath('errors', ['password' => ['كلمة المرور غير صحيحة.']]);
}

it('deletes the account, its tokens and its codes', function () {
    $this->user->createToken('tablet');
    ($this->addCodes)($this->user);

    ($this->deleteAccount)()->assertNoContent();

    expect(User::count())->toBe(0)
        ->and(PersonalAccessToken::count())->toBe(0)
        ->and(VerificationCode::count())->toBe(0);
});

it('does not touch another account', function () {
    $other = User::factory()->create();
    $other->createToken('phone');
    ($this->addCodes)($other);

    ($this->deleteAccount)()->assertNoContent();

    expect(User::pluck('id')->all())->toBe([$other->id])
        ->and($other->tokens()->count())->toBe(1)
        ->and(VerificationCode::where('user_id', $other->id)->count())->toBe(2);
});

it('logs out every phone', function () {
    $tablet = $this->user->createToken('tablet')->plainTextToken;

    ($this->deleteAccount)()->assertNoContent();

    foreach ([$this->token, $tablet] as $token) {
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/logout')
            ->assertUnauthorized()
            ->assertJsonPath('code', 'unauthenticated');
    }
});

it('leaves no account to log in to or to reset', function () {
    ($this->deleteAccount)()->assertNoContent();

    $this->postJson('/api/v1/login', [
        'email' => DELETED_EMAIL,
        'password' => RIGHT_PASSWORD,
        'device_id' => '11111111-1111-4111-8111-111111111111',
    ])->assertUnauthorized()->assertJsonPath('code', 'invalid_credentials');

    $this->postJson('/api/v1/password/forgot', ['email' => DELETED_EMAIL])
        ->assertNotFound()
        ->assertJsonPath('code', 'account_not_found');
});

it('lets the same email sign up again, as a new account', function () {
    ($this->deleteAccount)()->assertNoContent();

    $this->postJson('/api/v1/register', [
        'name' => 'Salma',
        'email' => DELETED_EMAIL,
        'password' => 'another-password',
    ])->assertCreated();

    $new = User::sole();
    expect($new->id)->not->toBe($this->user->id)
        ->and($new->hasVerifiedEmail())->toBeFalse();
});

it('refuses a wrong password and deletes nothing', function () {
    assertWrongPassword(($this->deleteAccount)('wrong-password'));

    expect(User::count())->toBe(1)
        ->and($this->user->tokens()->count())->toBe(1);
});

it('needs a password, and does not count a missing one as wrong', function (mixed $password) {
    foreach (range(1, 6) as $i) {
        ($this->deleteAccount)($password)->assertUnprocessable()->assertJsonValidationErrors('password');
    }

    ($this->deleteAccount)()->assertNoContent();
})->with([
    'missing' => [null],
    'empty' => [''],
    'not a string' => [['right-password']],
]);

it('blocks even the right password for a minute after 5 wrong ones', function () {
    foreach (range(1, 5) as $i) {
        assertWrongPassword(($this->deleteAccount)('wrong-password'));
    }

    ($this->deleteAccount)()
        ->assertTooManyRequests()
        ->assertHeader('Retry-After', 60)
        ->assertJsonPath('code', 'too_many_attempts');
    expect(User::count())->toBe(1);

    $this->travel(61)->seconds();
    ($this->deleteAccount)()->assertNoContent();
});

it('counts the wrong passwords of each account separately', function () {
    $other = User::factory()->create();
    $otherToken = $other->createToken('phone')->plainTextToken;

    foreach (range(1, 6) as $i) {
        ($this->deleteAccount)('wrong-password', $otherToken);
    }

    ($this->deleteAccount)()->assertNoContent();
});

it('refuses a request without a valid token', function (array $headers) {
    $this->postJson('/api/v1/account/delete', ['password' => RIGHT_PASSWORD], $headers)
        ->assertUnauthorized()
        ->assertJsonPath('code', 'unauthenticated');

    expect(User::count())->toBe(1);
})->with([
    'no token' => [[]],
    'wrong token' => [['Authorization' => 'Bearer 1|wrong']],
]);

it('keeps the tokens when the account cannot be deleted', function () {
    User::deleting(fn () => throw new RuntimeException('The database failed.'));

    ($this->deleteAccount)()->assertServerError();

    expect(User::count())->toBe(1)
        ->and($this->user->tokens()->count())->toBe(1);
});
