<?php

use App\Http\Controllers\Auth\CheckResetCodeController;
use App\Http\Controllers\Auth\DeleteAccountController;
use App\Http\Controllers\Auth\ForgotPasswordController;
use App\Http\Controllers\Auth\LoginController;
use App\Http\Controllers\Auth\LogoutController;
use App\Http\Controllers\Auth\RegisterController;
use App\Http\Controllers\Auth\ResendCodeController;
use App\Http\Controllers\Auth\ResetPasswordController;
use App\Http\Controllers\Auth\VerifyEmailController;
use App\Http\Controllers\HealthController;
use Illuminate\Support\Facades\Route;

// Every route in this file is served under /api/v1 (see bootstrap/app.php).

Route::get('/health', HealthController::class)->name('health');

// 10 requests per minute for each IP address. The last value keeps this count
// separate from other limited routes.
Route::post('/register', RegisterController::class)
    ->middleware('throttle:10,1,register')
    ->name('api.register');

// LoginController limits the failed attempts itself. The names start with "api."
// because Laravel sends the dashboard's guests to the route named "login" (1.6).
Route::post('/login', LoginController::class)->name('api.login');

// VerificationCodes also limits the codes sent to one address and the wrong
// attempts for one code.
Route::post('/email/verify', VerifyEmailController::class)
    ->middleware('throttle:10,1,verify-email')
    ->name('api.email.verify');
Route::post('/email/resend', ResendCodeController::class)
    ->middleware('throttle:10,1,resend-code')
    ->name('api.email.resend');

Route::post('/password/forgot', ForgotPasswordController::class)
    ->middleware('throttle:10,1,forgot-password')
    ->name('api.password.forgot');
Route::post('/password/check-code', CheckResetCodeController::class)
    ->middleware('throttle:10,1,check-reset-code')
    ->name('api.password.check-code');
Route::post('/password/reset', ResetPasswordController::class)
    ->middleware('throttle:10,1,reset-password')
    ->name('api.password.reset');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', LogoutController::class)->name('api.logout');

    // DeleteAccountController limits the wrong passwords itself.
    Route::post('/account/delete', DeleteAccountController::class)->name('api.account.delete');
});
