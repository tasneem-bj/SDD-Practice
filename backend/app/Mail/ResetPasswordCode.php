<?php

namespace App\Mail;

class ResetPasswordCode extends CodeEmail
{
    protected function texts(): string
    {
        return 'reset_password';
    }
}
