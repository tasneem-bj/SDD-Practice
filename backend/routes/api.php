<?php

use App\Http\Controllers\Auth\RegisterController;
use App\Http\Controllers\HealthController;
use Illuminate\Support\Facades\Route;

// Every route in this file is served under /api/v1 (see bootstrap/app.php).

Route::get('/health', HealthController::class)->name('health');

// 10 requests per minute for each IP address. The last value keeps this count
// separate from other limited routes.
Route::post('/register', RegisterController::class)
    ->middleware('throttle:10,1,register')
    ->name('register');
