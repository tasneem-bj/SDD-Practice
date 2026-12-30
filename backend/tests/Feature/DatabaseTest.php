<?php

use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

it('runs on in-memory SQLite', function () {
    expect(DB::connection()->getDriverName())->toBe('sqlite')
        ->and(DB::connection()->getDatabaseName())->toBe(':memory:');
});

it('creates the table', function (string $table) {
    expect(Schema::hasTable($table))->toBeTrue();
})->with([
    'users',
    'sessions',
    'cache',
    'cache_locks',
    'jobs',
    'job_batches',
    'failed_jobs',
]);

it('does not create password_reset_tokens', function () {
    expect(Schema::hasTable('password_reset_tokens'))->toBeFalse();
});

it('saves a user and reads it back', function () {
    $user = User::factory()->create();

    $found = User::find($user->id);

    expect($found)->not->toBeNull()
        ->and($found->name)->toBe($user->name)
        ->and($found->email)->toBe($user->email);
});
