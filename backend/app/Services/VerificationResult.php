<?php

namespace App\Services;

enum VerificationResult
{
    case RightCode;
    case InvalidCode;
    case ExpiredCode;
}
