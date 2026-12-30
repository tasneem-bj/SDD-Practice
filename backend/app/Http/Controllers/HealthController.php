<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Throwable;

class HealthController extends Controller
{
    /**
     * Report whether the app and its database are up.
     *
     * The endpoint is public, so the response never carries error details:
     * those go to the log instead.
     */
    public function __invoke(): JsonResponse
    {
        try {
            DB::select('select 1');
        } catch (Throwable $e) {
            Log::error('Health check: the database did not answer.', ['exception' => $e]);

            return response()->json(['status' => 'error', 'database' => 'error'], 503);
        }

        return response()->json(['status' => 'ok', 'database' => 'ok']);
    }
}
