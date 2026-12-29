<?php

namespace App\Providers;

use Illuminate\Support\Facades\DB;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // The dev database is shared: block migrate:fresh, migrate:reset,
        // migrate:rollback, migrate:refresh and db:wipe, except while tests run.
        DB::prohibitDestructiveCommands(! $this->runningTestsInMemory());
    }

    /**
     * The environment name alone isn't enough: "--env=testing" sets it on any
     * artisan command, while .env still points at the shared database.
     */
    private function runningTestsInMemory(): bool
    {
        return $this->app->runningUnitTests()
            && config('database.default') === 'sqlite'
            && config('database.connections.sqlite.database') === ':memory:';
    }
}
