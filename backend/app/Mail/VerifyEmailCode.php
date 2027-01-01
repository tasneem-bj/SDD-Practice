<?php

namespace App\Mail;

class VerifyEmailCode extends CodeEmail
{
    protected function texts(): string
    {
        return 'verify_email';
    }
}
