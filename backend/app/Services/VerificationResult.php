<?php

namespace App\Services;

enum VerificationResult
{
    case Verified;
    case InvalidCode;
    case ExpiredCode;
}
