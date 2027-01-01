<?php

use App\Mail\ResetPasswordCode;
use App\Mail\VerifyEmailCode;
use App\Models\User;
use App\Models\VerificationCode;
use Illuminate\Mail\MailManager;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\PersonalAccessToken;

const RESET_EMAIL = 'huda@example.com';
const OLD_PASSWORD = 'old-password';
const NEW_PASSWORD = 'new-password';

beforeEach(function () {
    Mail::fake();
    $this->freezeSecond();

    $this->user = User::factory()->create(['email' => RESET_EMAIL, 'password' => OLD_PASSWORD]);

    $this->forgot = fn (string $email = RESET_EMAIL) => $this->postJson('/api/v1/password/forgot', ['email' => $email]);
    $this->check = fn (string $code, string $email = RESET_EMAIL) => $this->postJson('/api/v1/password/check-code', [
        'email' => $email,
        'code' => $code,
    ]);
    $this->reset = fn (string $code, string $email = RESET_EMAIL, string $password = NEW_PASSWORD) => $this->postJson('/api/v1/password/reset', [
        'email' => $email,
        'code' => $code,
        'password' => $password,
    ]);
    $this->logIn = fn (string $password) => $this->postJson('/api/v1/login', [
        'email' => RESET_EMAIL,
        'password' => $password,
        'device_id' => '11111111-1111-4111-8111-111111111111',
    ]);

    $this->resetCode = fn (): string => Mail::sent(ResetPasswordCode::class)->last()->code;
    $this->wrongResetCode = fn (): string => ($this->resetCode)() === '111111' ? '222222' : '111111';
});

function assertResetCodeInvalid($response): void
{
    $response->assertStatus(400)->assertExactJson(['code' => 'invalid_code', 'message' => 'الرمز غير صحيح.']);
}

function assertResetCodeExpired($response): void
{
    $response->assertStatus(400)->assertExactJson([
        'code' => 'expired_code',
        'message' => 'انتهت صلاحية الرمز. يمكن طلب رمز جديد.',
    ]);
}

it('emails a code and keeps only its hash', function () {
    ($this->forgot)('HUDA@Example.com')->assertNoContent();

    Mail::assertSentCount(1);
    Mail::assertSent(fn (ResetPasswordCode $mail) => $mail->hasTo(RESET_EMAIL));

    $code = ($this->resetCode)();
    $saved = VerificationCode::sole();

    expect($code)->toMatch('/^[0-9]{6}$/')
        ->and($saved->purpose)->toBe('reset_password')
        ->and(json_encode($saved->getAttributes()))->not->toContain($code)
        ->and(Hash::check($code, $saved->code_hash))->toBeTrue();
});

it('writes the email in Arabic, with the code in the body but not in the subject', function () {
    $mail = new ResetPasswordCode('012345', 10);

    $mail->assertHasSubject('رمز استعادة كلمة المرور في نُمو');
    $mail->assertSeeInHtml('<html lang="ar" dir="rtl">', false);

    foreach (['رمز استعادة كلمة المرور:', '012345', 'الرمز صالح لمدة 10 دقائق.', 'كلمة المرور الحالية لن تتغير.'] as $text) {
        $mail->assertSeeInHtml($text);
        $mail->assertSeeInText($text);
    }
});

it('refuses an email with no account, without counting it', function () {
    foreach (range(1, 2) as $i) {
        ($this->forgot)('nobody@example.com')->assertNotFound()->assertExactJson([
            'code' => 'account_not_found',
            'message' => 'لا يوجد حساب بهذا البريد الإلكتروني.',
        ]);
    }

    assertResetCodeInvalid(($this->check)('123456', 'nobody@example.com'));
    assertResetCodeInvalid(($this->reset)('123456', 'nobody@example.com'));
    Mail::assertNothingSent();
});

it('checks the code without using it up, then changes the password once', function () {
    ($this->forgot)();
    $code = ($this->resetCode)();

    ($this->check)($code, 'HUDA@Example.com')->assertNoContent();
    ($this->check)($code)->assertNoContent();
    ($this->logIn)(OLD_PASSWORD)->assertOk();

    ($this->reset)($code, 'HUDA@Example.com')->assertNoContent();

    expect(VerificationCode::count())->toBe(0);
    ($this->logIn)(OLD_PASSWORD)->assertUnauthorized();
    ($this->logIn)(NEW_PASSWORD)->assertOk();

    assertResetCodeInvalid(($this->check)($code));
    assertResetCodeInvalid(($this->reset)($code, password: 'another-password'));
    ($this->logIn)(NEW_PASSWORD)->assertOk();
});

it('logs out every phone of the account, and no other account', function () {
    $tokens = [$this->user->createToken('phone-1'), $this->user->createToken('phone-2')];
    $other = User::factory()->create()->createToken('phone-3');
    ($this->forgot)();

    ($this->check)(($this->resetCode)())->assertNoContent();
    expect(PersonalAccessToken::count())->toBe(3);

    ($this->reset)(($this->resetCode)())->assertNoContent();

    expect(PersonalAccessToken::sole()->id)->toBe($other->accessToken->id);
    $this->postJson('/api/v1/logout', [], ['Authorization' => "Bearer {$tokens[0]->plainTextToken}"])
        ->assertUnauthorized()
        ->assertJsonPath('code', 'unauthenticated');
});

it('verifies an unverified account', function () {
    $this->user->forceFill(['email_verified_at' => null])->save();
    ($this->logIn)(OLD_PASSWORD)->assertForbidden();
    ($this->forgot)()->assertNoContent();
    expect(VerificationCode::count())->toBe(2);

    ($this->reset)(($this->resetCode)())->assertNoContent();

    expect($this->user->fresh()->hasVerifiedEmail())->toBeTrue()
        ->and(VerificationCode::count())->toBe(0);
    ($this->logIn)(NEW_PASSWORD)->assertOk();
});

it('keeps the date of an account that was already verified', function () {
    $verifiedAt = $this->user->email_verified_at;
    $this->travel(5)->minutes();
    ($this->forgot)();
    ($this->reset)(($this->resetCode)())->assertNoContent();

    expect($this->user->fresh()->email_verified_at->equalTo($verifiedAt))->toBeTrue();
});

it('keeps the codes of the two purposes apart', function () {
    $this->user->forceFill(['email_verified_at' => null])->save();
    ($this->logIn)(OLD_PASSWORD);
    ($this->forgot)();

    // Fixed codes, because two random ones can be the same.
    VerificationCode::where('purpose', 'verify_email')->update(['code_hash' => Hash::make('111111')]);
    VerificationCode::where('purpose', 'reset_password')->update(['code_hash' => Hash::make('222222')]);

    assertResetCodeInvalid(($this->check)('111111'));
    assertResetCodeInvalid(($this->reset)('111111'));
    assertResetCodeInvalid($this->postJson('/api/v1/email/verify', ['email' => RESET_EMAIL, 'code' => '222222']));

    expect($this->user->fresh()->hasVerifiedEmail())->toBeFalse();
});

it('counts the wrong attempts of both endpoints together, and ends the code at the 5th', function () {
    ($this->forgot)();
    $wrong = ($this->wrongResetCode)();

    assertResetCodeInvalid(($this->check)($wrong));
    assertResetCodeInvalid(($this->reset)($wrong));
    ($this->check)(($this->resetCode)())->assertNoContent();
    assertResetCodeInvalid(($this->check)($wrong));
    assertResetCodeInvalid(($this->reset)($wrong));
    assertResetCodeExpired(($this->check)($wrong));

    assertResetCodeExpired(($this->check)(($this->resetCode)()));
    assertResetCodeExpired(($this->reset)(($this->resetCode)()));
    ($this->logIn)(OLD_PASSWORD)->assertOk();
});

it('accepts a code until 10 minutes have passed', function () {
    ($this->forgot)();

    $this->travel(10 * 60 - 1)->seconds();
    ($this->reset)(($this->resetCode)())->assertNoContent();
});

it('refuses a code after 10 minutes, also when it was checked before', function () {
    ($this->forgot)();
    ($this->check)(($this->resetCode)())->assertNoContent();

    $this->travel(10 * 60 + 1)->seconds();
    assertResetCodeExpired(($this->reset)(($this->resetCode)()));
    ($this->logIn)(OLD_PASSWORD)->assertOk();
});

it('replaces the older code, and its wrong attempts', function () {
    ($this->forgot)();
    VerificationCode::sole()->update(['attempts' => 5, 'code_hash' => Hash::make('old')]);

    $this->travel(61)->seconds();
    ($this->forgot)()->assertNoContent();

    assertResetCodeInvalid(($this->check)(($this->wrongResetCode)()));
    ($this->reset)(($this->resetCode)())->assertNoContent();
});

it('sends one code per minute and 5 per hour, not counting verification codes', function () {
    $this->user->forceFill(['email_verified_at' => null])->save();
    ($this->logIn)(OLD_PASSWORD);
    Mail::assertSent(VerifyEmailCode::class, 1);

    ($this->forgot)()->assertNoContent();
    ($this->forgot)()
        ->assertTooManyRequests()
        ->assertHeader('Retry-After', 60)
        ->assertJsonPath('code', 'too_many_attempts');

    foreach (range(2, 5) as $i) {
        $this->travel(61)->seconds();
        ($this->forgot)()->assertNoContent();
    }

    $this->travel(61)->seconds();
    ($this->forgot)()->assertTooManyRequests();
    Mail::assertSent(ResetPasswordCode::class, 5);
});

it('refuses the 11th request in a minute from one IP address', function (string $path) {
    $send = fn (int $i) => $this->postJson($path, [
        'email' => "parent{$i}@example.com",
        'code' => '123456',
        'password' => NEW_PASSWORD,
    ]);

    foreach (range(1, 10) as $i) {
        expect($send($i)->status())->not->toBe(429);
    }

    $send(11)->assertTooManyRequests()->assertJsonPath('code', 'too_many_attempts');
})->with(['/api/v1/password/forgot', '/api/v1/password/check-code', '/api/v1/password/reset']);

it('says when the email cannot be sent, and does not count that try', function () {
    // A real SMTP connection that nobody answers.
    Mail::swap(new MailManager($this->app));
    config([
        'mail.default' => 'smtp',
        'mail.mailers.smtp.host' => '127.0.0.1',
        'mail.mailers.smtp.port' => 1,
    ]);
    Log::spy();

    foreach (range(1, 2) as $i) {
        ($this->forgot)()->assertStatus(503)->assertExactJson([
            'code' => 'email_not_sent',
            'message' => 'تعذّر إرسال الرمز. يرجى المحاولة مرة أخرى.',
        ]);
    }

    expect(VerificationCode::count())->toBe(0);
    Log::shouldHaveReceived('error')->times(2)->withArgs(
        fn (string $message, array $context) => array_keys($context) === ['error']
            && ! preg_match('/\b[0-9]{6}\b/', $message.$context['error']),
    );
});

it('refuses a password outside the sign-up rule, and the code still works', function (string $password, string $message) {
    ($this->forgot)();

    ($this->reset)(($this->resetCode)(), password: $password)
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['password' => $message]);
    ($this->logIn)(OLD_PASSWORD)->assertOk();

    ($this->reset)(($this->resetCode)())->assertNoContent();
})->with([
    '7 characters' => ['1234567', 'يجب ألا يقل عدد الأحرف في حقل كلمة المرور عن 8.'],
    '73 bytes' => [str_repeat('a', 73), 'كلمة المرور طويلة جدًا.'],
    '37 Arabic letters' => [str_repeat('م', 37), 'كلمة المرور طويلة جدًا.'],
]);

it('refuses a missing or invalid field', function (string $path, string $field, mixed $value, string $message) {
    $this->postJson("/api/v1/password/{$path}", [
        'email' => RESET_EMAIL,
        'code' => '123456',
        'password' => NEW_PASSWORD,
        $field => $value,
    ])
        ->assertUnprocessable()
        ->assertJsonValidationErrors([$field => $message]);
})->with([
    'forgot: no email' => ['forgot', 'email', null, 'حقل البريد الإلكتروني مطلوب.'],
    'forgot: invalid email' => ['forgot', 'email', 'huda@mail', 'البريد الإلكتروني'],
    'check-code: no email' => ['check-code', 'email', null, 'حقل البريد الإلكتروني مطلوب.'],
    'check-code: 5 digits' => ['check-code', 'code', '12345', 'رمز التحقق'],
    'reset: no code' => ['reset', 'code', null, 'حقل رمز التحقق مطلوب.'],
    'reset: letters in the code' => ['reset', 'code', '12a456', 'رمز التحقق'],
    'reset: no password' => ['reset', 'password', null, 'حقل كلمة المرور مطلوب.'],
]);
