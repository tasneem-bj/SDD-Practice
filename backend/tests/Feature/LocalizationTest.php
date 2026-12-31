<?php

use Illuminate\Support\Arr;
use Illuminate\Support\Facades\Validator;

it('shows the home page in Arabic and RTL', function () {
    $this->get('/')
        ->assertOk()
        ->assertSee('<html lang="ar" dir="rtl">', false)
        ->assertSee('<h1>لوحة التحكم — متابعة صحة الطفل</h1>', false);
});

it('shows dates with Arabic month names and Western digits', function () {
    $this->travelTo('2026-12-30 12:00:00');

    $this->get('/')->assertSee('تاريخ اليوم: 30 ديسمبر 2026');
});

it('gives validation messages in Arabic', function () {
    $validator = Validator::make([], ['email' => 'required']);

    expect($validator->errors()->first('email'))->toBe('حقل البريد الإلكتروني مطلوب.');
});

it('translates every message of Laravel, with the same placeholders', function (string $file) {
    // "custom" holds only an example, and "attributes" is ours to fill.
    $messages = fn (string $path) => Arr::dot(Arr::except(require $path, ['custom', 'attributes']));
    $placeholders = function (string $message) {
        preg_match_all('/:[a-z]+/', $message, $matches);

        return collect($matches[0])->unique()->sort()->values()->all();
    };

    $english = $messages(base_path("vendor/laravel/framework/src/Illuminate/Translation/lang/en/{$file}.php"));
    $arabic = $messages(lang_path("ar/{$file}.php"));

    expect(array_diff(array_keys($english), array_keys($arabic)))->toBe([]);

    foreach ($english as $key => $message) {
        expect($placeholders($arabic[$key]))->toBe($placeholders($message), "{$file}.{$key}");
    }
})->with(['auth', 'pagination', 'passwords', 'validation']);
