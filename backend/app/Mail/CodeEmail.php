<?php

namespace App\Mail;

use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;

/**
 * An email with a 6-digit code. Each one has its own texts in lang/ar/emails.php.
 */
abstract class CodeEmail extends Mailable
{
    public function __construct(
        public readonly string $code,
        public readonly int $minutes,
    ) {}

    /**
     * The name of its texts in lang/ar/emails.php.
     */
    abstract protected function texts(): string;

    /**
     * The subject shows on a locked phone, so the code isn't in it.
     */
    public function envelope(): Envelope
    {
        return new Envelope(subject: __("emails.{$this->texts()}.subject"));
    }

    public function content(): Content
    {
        return new Content(
            view: 'emails.code',
            text: 'emails.code-text',
            with: ['texts' => "emails.{$this->texts()}"],
        );
    }
}
