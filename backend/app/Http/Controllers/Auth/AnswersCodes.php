<?php

namespace App\Http\Controllers\Auth;

use App\Services\VerificationResult;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

/**
 * The answer to a 6-digit code, the same on every endpoint that takes one.
 */
trait AnswersCodes
{
    private function answer(VerificationResult $result): Response|JsonResponse
    {
        return match ($result) {
            VerificationResult::RightCode => response()->noContent(),
            VerificationResult::InvalidCode => $this->refuse('invalid_code'),
            VerificationResult::ExpiredCode => $this->refuse('expired_code'),
        };
    }

    private function refuse(string $code): JsonResponse
    {
        return response()->json(['code' => $code, 'message' => __("auth.{$code}")], 400);
    }
}
