<?php

use App\Models\User;

beforeEach(function () {
    $this->user = User::factory()->create();
});

it('ends the token used in the request', function () {
    $token = $this->user->createToken('phone')->plainTextToken;

    $this->withToken($token)->postJson('/api/v1/logout')->assertNoContent();

    // Without this, Laravel remembers the user from the first request.
    $this->app['auth']->forgetGuards();

    $this->withToken($token)->postJson('/api/v1/logout')
        ->assertUnauthorized()
        ->assertJsonPath('code', 'unauthenticated');
});

it('keeps the parent logged in on other devices', function () {
    $phone = $this->user->createToken('phone')->plainTextToken;
    $this->user->createToken('tablet');

    $this->withToken($phone)->postJson('/api/v1/logout')->assertNoContent();

    expect($this->user->tokens()->pluck('name')->all())->toBe(['tablet']);
});

it('refuses a request without a valid token, as JSON', function (array $headers) {
    // post() sends no "Accept: application/json", unlike postJson().
    $this->post('/api/v1/logout', [], $headers)
        ->assertUnauthorized()
        ->assertExactJson([
            'code' => 'unauthenticated',
            'message' => 'يرجى تسجيل الدخول.',
        ]);
})->with([
    'no token' => [[]],
    'no token, with an Accept header' => [['Accept' => 'application/json']],
    'wrong token' => [['Authorization' => 'Bearer 1|wrong']],
]);
