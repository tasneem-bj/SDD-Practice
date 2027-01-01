<?php

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\PersonalAccessToken;

function registration(array $changes = []): array
{
    return [
        'name' => 'منى',
        'email' => 'mona@example.com',
        'password' => 'test-password',
        ...$changes,
    ];
}

it('creates an account and returns it without a token', function () {
    $response = $this->postJson('/api/v1/register', registration());

    $user = User::sole();

    $response->assertCreated()->assertExactJson([
        'user' => ['id' => $user->id, 'name' => 'منى', 'email' => 'mona@example.com'],
    ]);

    expect(PersonalAccessToken::count())->toBe(0);
});

it('saves the password hashed and the email in lowercase', function () {
    $this->postJson('/api/v1/register', registration(['email' => 'Mona@Example.COM']))
        ->assertCreated()
        ->assertJsonPath('user.email', 'mona@example.com');

    $user = User::sole();

    expect($user->email)->toBe('mona@example.com')
        ->and($user->password)->not->toBe('test-password')
        ->and(Hash::check('test-password', $user->password))->toBeTrue();
});

it('refuses a missing or invalid field with an Arabic message', function (string $field, mixed $value, string $message) {
    $this->postJson('/api/v1/register', registration([$field => $value]))
        ->assertUnprocessable()
        ->assertJsonValidationErrors([$field => $message])
        ->assertJsonCount(1, 'errors');

    expect(User::count())->toBe(0);
})->with([
    'no name' => ['name', null, 'حقل الاسم مطلوب.'],
    'long name' => ['name', str_repeat('a', 256), 'يجب ألا يزيد عدد الأحرف في حقل الاسم على 255.'],
    'no email' => ['email', null, 'حقل البريد الإلكتروني مطلوب.'],
    'email without a full domain' => ['email', 'mona@mail', 'البريد الإلكتروني'],
    'email that is not text' => ['email', ['mona@example.com'], 'يجب أن يكون حقل البريد الإلكتروني نصًا.'],
    'no password' => ['password', null, 'حقل كلمة المرور مطلوب.'],
    '7 characters' => ['password', '1234567', 'يجب ألا يقل عدد الأحرف في حقل كلمة المرور عن 8.'],
    '7 Arabic letters (14 bytes)' => ['password', str_repeat('م', 7), 'يجب ألا يقل عدد الأحرف في حقل كلمة المرور عن 8.'],
    'password that is not text' => ['password', ['test-password'], 'يجب أن يكون حقل كلمة المرور نصًا.'],
]);

it('answers entirely in Arabic when several fields fail', function (array $request, string $message) {
    $this->postJson('/api/v1/register', $request)
        ->assertUnprocessable()
        ->assertJsonPath('message', $message);
})->with([
    'two fields' => [['name' => 'منى'], 'حقل البريد الإلكتروني مطلوب. (وخطأ آخر)'],
    'three fields' => [[], 'حقل الاسم مطلوب. (وخطآن آخران)'],
]);

it('accepts a password of exactly 72 bytes', function (string $password) {
    $this->postJson('/api/v1/register', registration(['password' => $password]))->assertCreated();

    expect(Hash::check($password, User::sole()->password))->toBeTrue();
})->with([
    '72 English letters' => [str_repeat('a', 72)],
    '36 Arabic letters' => [str_repeat('م', 36)],
]);

it('refuses a password over 72 bytes', function (string $password) {
    $this->postJson('/api/v1/register', registration(['password' => $password]))
        ->assertUnprocessable()
        ->assertJsonPath('errors.password', [
            'كلمة المرور طويلة جدًا. الحد الأقصى 72 حرفًا إنجليزيًا أو 36 حرفًا عربيًا.',
        ]);

    expect(User::count())->toBe(0);
})->with([
    '73 English letters' => [str_repeat('a', 73)],
    '37 Arabic letters' => [str_repeat('م', 37)],
]);

it('refuses an email that is already used, whatever its capitals', function (string $email) {
    User::factory()->create(['email' => 'mona@example.com']);

    $this->postJson('/api/v1/register', registration(['email' => $email]))
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['email' => 'قيمة حقل البريد الإلكتروني مستخدمة من قبل.']);

    expect(User::count())->toBe(1);
})->with(['mona@example.com', 'MONA@Example.com']);

it('refuses the 11th registration in a minute', function () {
    $this->freezeTime();

    foreach (range(1, 10) as $i) {
        $this->postJson('/api/v1/register', registration(['email' => "mona{$i}@example.com"]))->assertCreated();
    }

    $this->postJson('/api/v1/register', registration())
        ->assertTooManyRequests()
        ->assertExactJson([
            'code' => 'too_many_attempts',
            'message' => 'محاولات كثيرة. يمكن المحاولة مرة أخرى بعد 60 ثانية.',
        ]);
});
