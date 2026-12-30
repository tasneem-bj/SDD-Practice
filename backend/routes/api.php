<?php

use App\Http\Controllers\HealthController;
use Illuminate\Support\Facades\Route;

// Every route in this file is served under /api/v1 (see bootstrap/app.php).

Route::get('/health', HealthController::class)->name('health');
