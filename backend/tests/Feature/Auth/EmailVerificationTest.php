<?php

use App\Mail\VerifyEmailCode;
use App\Models\User;
use App\Models\VerificationCode;
use Illuminate\Mail\MailManager;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\PersonalAccessToken;

const EMAIL = 'mona@example.com';

beforeEach(function () {
    Mail::fake();
    $this->freezeSecond();

    $this->register = fn () => $this->postJson('/api/v1/register', [
        'name' => 'منى',
        'email' => EMAIL,
        'password' => 'test-password',
    ]);
    $this->verify = fn (mixed $code, string $email = EMAIL) => $this->postJson('/api/v1/email/verify', [
        'email' => $email,
        'code' => $code,
    ]);
    $this->resend = fn (string $email = EMAIL) => $this->postJson('/api/v1/email/resend', ['email' => $email]);

    $this->lastCode = fn (): string => Mail::sent(VerifyEmailCode::class)->last()->code;
    $this->wrongCode = fn (): string => ($this->lastCode)() === '111111' ? '222222' : '111111';

    // A real SMTP connection that nobody answers.
    $this->breakEmail = function () {
        Mail::swap(new MailManager($this->app));
        config([
            'mail.default' => 'smtp',
            'mail.mailers.smtp.host' => '127.0.0.1',
            'mail.mailers.smtp.port' => 1,
        ]);
    };
});

function assertCodeRefused($response, string $code, string $message): void
{
    $response->assertStatus(400)->assertExactJson(['code' => $code, 'message' => $message]);
}

function assertInvalid($response): void
{
    assertCodeRefused($response, 'invalid_code', 'الرمز غير صحيح.');
}

function assertExpired($response): void
{
    assertCodeRefused($response, 'expired_code', 'انتهت صلاحية الرمز. يمكن طلب رمز جديد.');
}

it('emails a code after sign-up and keeps only its hash', function () {
    ($this->register)()->assertCreated();

    Mail::assertSent(VerifyEmailCode::class, 1);
    Mail::assertSent(fn (VerifyEmailCode $mail) => $mail->hasTo(EMAIL));

    $code = ($this->lastCode)();
    $saved = VerificationCode::sole();

    expect($code)->toMatch('/^[0-9]{6}$/')
        ->and($saved->purpose)->toBe('verify_email')
        ->and(json_encode($saved->getAttributes()))->not->toContain($code)
        ->and(Hash::check($code, $saved->code_hash))->toBeTrue()
        ->and($saved->toArray())->not->toHaveKey('code_hash')
        ->and(User::sole()->hasVerifiedEmail())->toBeFalse();
});

it('writes the email in Arabic, with the code in the body but not in the subject', function () {
    $mail = new VerifyEmailCode('012345', 10);

    $mail->assertHasSubject('رمز تأكيد الحساب في نُمو');
    $mail->assertSeeInHtml('<html lang="ar" dir="rtl">', false);

    foreach (['012345', 'الرمز صالح لمدة 10 دقائق.', 'يمكن تجاهل هذه الرسالة إن لم يُطلب إنشاء حساب.'] as $text) {
        $mail->assertSeeInHtml($text);
        $mail->assertSeeInText($text);
    }
});

it('verifies the account once with the right code, and returns no token', function () {
    ($this->register)();
    $code = ($this->lastCode)();

    ($this->verify)($code, 'MONA@Example.com')->assertNoContent();

    expect(User::sole()->hasVerifiedEmail())->toBeTrue()
        ->and(VerificationCode::count())->toBe(0)
        ->and(PersonalAccessToken::count())->toBe(0);

    assertInvalid(($this->verify)($code));

    $this->postJson('/api/v1/login', [
        'email' => EMAIL,
        'password' => 'test-password',
        'device_id' => '11111111-1111-4111-8111-111111111111',
    ])->assertOk();
});

it('accepts a code that starts with 0', function () {
    ($this->register)();
    VerificationCode::sole()->update(['code_hash' => Hash::make('012345')]);

    ($this->verify)('012345')->assertNoContent();
});

it('ends the code at the 5th wrong attempt', function () {
    ($this->register)();

    foreach (range(1, 4) as $i) {
        assertInvalid(($this->verify)(($this->wrongCode)()));
    }

    assertExpired(($this->verify)(($this->wrongCode)()));
    assertExpired(($this->verify)(($this->lastCode)()));

    expect(User::sole()->hasVerifiedEmail())->toBeFalse();
});

it('accepts a code until 10 minutes have passed', function () {
    ($this->register)();

    $this->travel(10 * 60 - 1)->seconds();
    ($this->verify)(($this->lastCode)())->assertNoContent();
});

it('refuses a code after 10 minutes', function () {
    ($this->register)();

    $this->travel(10 * 60 + 1)->seconds();
    assertExpired(($this->verify)(($this->lastCode)()));
});

it('replaces the older code, and its wrong attempts', function () {
    ($this->register)();
    VerificationCode::sole()->update(['attempts' => 5, 'code_hash' => Hash::make('old')]);

    $this->travel(61)->seconds();
    ($this->resend)()->assertNoContent();

    expect(VerificationCode::sole()->attempts)->toBe(0);
    ($this->verify)(($this->lastCode)())->assertNoContent();
});

it('refuses the older code after a resend', function () {
    ($this->register)();
    $first = ($this->lastCode)();
    $this->travel(61)->seconds();
    ($this->resend)();

    // One time in a million, both codes are the same.
    if ($first !== ($this->lastCode)()) {
        assertInvalid(($this->verify)($first));
    }
});

it('answers the same for an email with nothing to verify, and sends nothing', function (bool $verified) {
    if ($verified) {
        User::factory()->create(['email' => EMAIL]);
    }

    ($this->resend)()->assertNoContent();
    ($this->resend)()->assertTooManyRequests();
    assertInvalid(($this->verify)('123456'));

    Mail::assertNothingSent();
})->with(['unknown' => false, 'already verified' => true]);

it('sends one code per minute, counting the one from sign-up', function () {
    ($this->register)();

    ($this->resend)()
        ->assertTooManyRequests()
        ->assertHeader('Retry-After', 60)
        ->assertExactJson([
            'code' => 'too_many_attempts',
            'message' => 'محاولات كثيرة. يمكن المحاولة مرة أخرى بعد 60 ثانية.',
        ]);

    $this->travel(61)->seconds();
    ($this->resend)()->assertNoContent();

    Mail::assertSentCount(2);
});

it('sends 5 codes per hour, counting those from sign-up and log-in', function () {
    ($this->register)();
    $this->travel(61)->seconds();
    $this->postJson('/api/v1/login', [
        'email' => EMAIL,
        'password' => 'test-password',
        'device_id' => '11111111-1111-4111-8111-111111111111',
    ])->assertForbidden();

    foreach (range(3, 5) as $i) {
        $this->travel(61)->seconds();
        ($this->resend)()->assertNoContent();
    }

    $this->travel(61)->seconds();
    $wait = (int) ($this->resend)()->assertTooManyRequests()->headers->get('Retry-After');

    expect($wait)->toBe(3600 - 5 * 61);
    Mail::assertSentCount(5);

    // Another address isn't affected.
    ($this->resend)('sara@example.com')->assertNoContent();

    $this->travel($wait + 1)->seconds();
    ($this->resend)()->assertNoContent();
    Mail::assertSentCount(6);
});

it('refuses the 11th request in a minute from one IP address', function (string $path) {
    foreach (range(1, 10) as $i) {
        $status = $this->postJson($path, ['email' => "parent{$i}@example.com", 'code' => '123456'])->status();
        expect($status)->not->toBe(429);
    }

    $this->postJson($path, ['email' => 'parent11@example.com', 'code' => '123456'])
        ->assertTooManyRequests()
        ->assertJsonPath('code', 'too_many_attempts');
})->with(['/api/v1/email/verify', '/api/v1/email/resend']);

it('still creates the account when the email cannot be sent', function () {
    ($this->breakEmail)();
    Log::spy();

    ($this->register)()->assertCreated();
    ($this->resend)()->assertStatus(503)->assertExactJson([
        'code' => 'email_not_sent',
        'message' => 'تعذّر إرسال الرمز. يرجى المحاولة مرة أخرى.',
    ]);

    // A failed email doesn't count, so the next try isn't refused.
    ($this->resend)()->assertStatus(503);

    expect(User::count())->toBe(1)
        ->and(VerificationCode::count())->toBe(0);

    Log::shouldHaveReceived('error')->times(3)->withArgs(
        fn (string $message, array $context) => array_keys($context) === ['error']
            && is_string($context['error'])
            && ! preg_match('/\b[0-9]{6}\b/', $message.$context['error']),
    );
});

it('keeps the older code when a new one cannot be sent', function () {
    ($this->register)();
    $code = ($this->lastCode)();
    $this->travel(61)->seconds();
    ($this->breakEmail)();

    ($this->resend)()->assertStatus(503);
    ($this->verify)($code)->assertNoContent();
});

it('refuses a missing or invalid field', function (string $path, string $field, mixed $value, string $message) {
    $this->postJson($path, ['email' => EMAIL, 'code' => '123456', $field => $value])
        ->assertUnprocessable()
        ->assertJsonValidationErrors([$field => $message]);
})->with([
    'verify: no email' => ['/api/v1/email/verify', 'email', null, 'حقل البريد الإلكتروني مطلوب.'],
    'verify: no code' => ['/api/v1/email/verify', 'code', null, 'حقل رمز التحقق مطلوب.'],
    'verify: 5 digits' => ['/api/v1/email/verify', 'code', '12345', 'يجب أن يكون عدد الأرقام في حقل رمز التحقق هو 6.'],
    'verify: letters' => ['/api/v1/email/verify', 'code', '12a456', 'رمز التحقق'],
    'resend: no email' => ['/api/v1/email/resend', 'email', null, 'حقل البريد الإلكتروني مطلوب.'],
    'resend: invalid email' => ['/api/v1/email/resend', 'email', 'mona@mail', 'البريد الإلكتروني'],
]);
