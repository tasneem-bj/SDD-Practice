<?php

namespace Tests;

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use RuntimeException;

abstract class TestCase extends BaseTestCase
{
    /**
     * Check the database right after the application boots, which is before
     * RefreshDatabase gets a chance to rebuild it.
     */
    public function createApplication(): Application
    {
        $app = parent::createApplication();

        $this->ensureInMemoryDatabase($app);

        return $app;
    }

    /**
     * Refuse to run on anything but in-memory SQLite, so that a cached config or
     * a real environment variable can't point the tests at the shared database.
     */
    private function ensureInMemoryDatabase(Application $app): void
    {
        $default = $app['config']['database.default'];

        // Resolved from the final settings (DB_URL included), without connecting.
        $connection = $app['db']->connection();

        if ($default === 'sqlite'
            && $connection->getDriverName() === 'sqlite'
            && $connection->getDatabaseName() === ':memory:') {
            return;
        }

        throw new RuntimeException(
            "Tests only run on in-memory SQLite, but the default connection is [{$default}] "
            ."with the database [{$connection->getDatabaseName()}]. Nothing was changed. "
            .'Run "php artisan config:clear" and check for DB_* environment variables.'
        );
    }
}
