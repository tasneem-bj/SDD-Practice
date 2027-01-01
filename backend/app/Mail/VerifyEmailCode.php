<?php

namespace App\Mail;

use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;

class VerifyEmailCode extends Mailable
{
    public function __construct(
        public readonly string $code,
        public readonly int $minutes,
    ) {}

    /**
     * The subject shows on a locked phone, so the code isn't in it.
     */
    public function envelope(): Envelope
    {
        return new Envelope(subject: __('emails.verify_email.subject'));
    }

    public function content(): Content
    {
        return new Content(
            view: 'emails.verify-email-code',
            text: 'emails.verify-email-code-text',
        );
    }
}
