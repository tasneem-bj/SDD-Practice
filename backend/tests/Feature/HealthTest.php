<?php

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

it('reports ok when the database answers', function () {
    $this->getJson('/api/v1/health')
        ->assertOk()
        ->assertExactJson(['status' => 'ok', 'database' => 'ok']);
});

it('reports an error without details when the database does not answer', function () {
    Log::spy();

    // Point the default connection at a database file that doesn't exist,
    // and switch back afterwards so RefreshDatabase can clean up.
    $default = config('database.default');
    config([
        'database.connections.unreachable' => [
            'driver' => 'sqlite',
            'database' => '/nonexistent/health-check.sqlite',
        ],
        'database.default' => 'unreachable',
    ]);

    try {
        $response = $this->getJson('/api/v1/health');
    } finally {
        config(['database.default' => $default]);
        DB::purge('unreachable');
    }

    $response->assertStatus(503)
        ->assertExactJson(['status' => 'error', 'database' => 'error']);

    expect($response->getContent())->not->toContain('nonexistent')
        ->not->toContain('sqlite');

    Log::shouldHaveReceived('error')->once();
});

it('needs no authentication and starts no session', function () {
    $this->get('/api/v1/health')
        ->assertOk()
        ->assertCookieMissing(config('session.cookie'));
});
