<?php

use App\Mail\VerifyEmailCode;
use App\Models\User;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\PersonalAccessToken;

const PHONE = '11111111-1111-4111-8111-111111111111';
const TABLET = '22222222-2222-4222-8222-222222222222';

function credentials(array $changes = []): array
{
    return [
        'email' => 'mona@example.com',
        'password' => 'test-password',
        'device_id' => PHONE,
        ...$changes,
    ];
}

beforeEach(function () {
    $this->user = User::factory()->create([
        'name' => 'منى',
        'email' => 'mona@example.com',
        'password' => 'test-password',
    ]);

    $this->logIn = fn (array $changes = []) => $this->postJson('/api/v1/login', credentials($changes));

    // Laravel remembers the user between two requests of one test, so a deleted
    // token would seem to work without forgetGuards().
    $this->logOut = function (string $token) {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token)->postJson('/api/v1/logout');
    };
});

it('returns a token that works, and the account', function () {
    $response = ($this->logIn)()->assertOk();
    $token = $response->json('token');

    expect($token)->toBeString()->not->toBeEmpty();

    $response->assertExactJson([
        'token' => $token,
        'user' => ['id' => $this->user->id, 'name' => 'منى', 'email' => 'mona@example.com'],
    ]);

    // Only a hash of the token is saved.
    expect(PersonalAccessToken::sole()->token)->not->toBe($token)
        ->and($token)->not->toContain(PersonalAccessToken::sole()->token);

    ($this->logOut)($token)->assertNoContent();
});

it('ignores capitals in the email', function () {
    ($this->logIn)(['email' => 'MONA@Example.com'])->assertOk();
});

it('gives the same answer for a wrong password and an unknown email', function (array $changes) {
    ($this->logIn)($changes)
        ->assertUnauthorized()
        ->assertExactJson([
            'code' => 'invalid_credentials',
            'message' => 'البريد أو كلمة المرور غير صحيحة',
        ]);

    expect(PersonalAccessToken::count())->toBe(0);
})->with([
    'wrong password' => [['password' => 'wrong-password']],
    'unknown email' => [['email' => 'nobody@example.com']],
]);

it('refuses a missing or invalid field', function (string $field, mixed $value, string $message) {
    ($this->logIn)([$field => $value])
        ->assertUnprocessable()
        ->assertJsonValidationErrors([$field => $message]);
})->with([
    'no email' => ['email', null, 'حقل البريد الإلكتروني مطلوب.'],
    'invalid email' => ['email', 'mona@mail', 'البريد الإلكتروني'],
    'no password' => ['password', null, 'حقل كلمة المرور مطلوب.'],
    'no device_id' => ['device_id', null, 'حقل معرّف الجهاز مطلوب.'],
    'device_id that is not a UUID' => ['device_id', 'my-phone', 'يجب أن يكون حقل معرّف الجهاز معرّف UUID صالحًا.'],
]);

it('ends the older token of the same device', function () {
    $first = ($this->logIn)()->json('token');
    $second = ($this->logIn)()->json('token');

    ($this->logOut)($first)->assertUnauthorized();
    ($this->logOut)($second)->assertNoContent();
});

it('ends the older token of the same device when another account logs in', function () {
    User::factory()->create(['email' => 'sara@example.com', 'password' => 'test-password']);

    $mona = ($this->logIn)()->json('token');
    $sara = ($this->logIn)(['email' => 'sara@example.com'])->json('token');

    ($this->logOut)($mona)->assertUnauthorized();
    ($this->logOut)($sara)->assertNoContent();
});

it('keeps the tokens of two different devices', function () {
    $phone = ($this->logIn)()->json('token');
    $tablet = ($this->logIn)(['device_id' => TABLET])->json('token');

    ($this->logOut)($phone)->assertNoContent();
    ($this->logOut)($tablet)->assertNoContent();
});

it('refuses the 6th attempt after 5 failures, until a minute has passed', function () {
    $this->freezeTime();

    foreach (range(1, 5) as $i) {
        ($this->logIn)(['password' => 'wrong-password'])->assertUnauthorized();
    }

    ($this->logIn)()
        ->assertTooManyRequests()
        ->assertHeader('Retry-After', 60)
        ->assertExactJson([
            'code' => 'too_many_attempts',
            'message' => 'محاولات كثيرة. يمكن المحاولة مرة أخرى بعد 60 ثانية.',
        ]);

    // Another account isn't affected.
    ($this->logIn)(['email' => 'nobody@example.com'])->assertUnauthorized();

    $this->travel(61)->seconds();

    ($this->logIn)()->assertOk();
});

it('clears the failed attempts after a successful log-in', function () {
    foreach (range(1, 2) as $round) {
        foreach (range(1, 4) as $i) {
            ($this->logIn)(['password' => 'wrong-password'])->assertUnauthorized();
        }

        ($this->logIn)()->assertOk();
    }
});

it('refuses an unverified account and emails a code, once a minute at most', function () {
    Mail::fake();
    $this->user->forceFill(['email_verified_at' => null])->save();

    foreach (range(1, 2) as $i) {
        ($this->logIn)()->assertForbidden()->assertExactJson([
            'code' => 'email_unverified',
            'message' => 'يرجى تأكيد البريد الإلكتروني قبل تسجيل الدخول.',
        ]);
        Mail::assertSentCount(1);
    }

    $this->travel(61)->seconds();
    ($this->logIn)()->assertForbidden();

    Mail::assertSent(VerifyEmailCode::class, 2);
    Mail::assertSent(fn (VerifyEmailCode $mail) => $mail->hasTo('mona@example.com'));
    expect(PersonalAccessToken::count())->toBe(0);
});

it('does not show that an account is unverified when the password is wrong', function () {
    Mail::fake();
    $this->user->forceFill(['email_verified_at' => null])->save();

    ($this->logIn)(['password' => 'wrong-password'])
        ->assertUnauthorized()
        ->assertJsonPath('code', 'invalid_credentials');

    Mail::assertNothingSent();
});
