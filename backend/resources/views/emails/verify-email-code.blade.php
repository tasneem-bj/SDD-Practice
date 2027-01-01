<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ __('emails.verify_email.subject') }}</title>
</head>
{{-- Email apps ignore style sheets, so the styles are inline. --}}
<body style="margin: 0; padding: 24px; background-color: #FFFCF7; color: #2F3A56; font-family: Tajawal, Tahoma, Arial, sans-serif; font-size: 16px; line-height: 1.6;">
    <div dir="rtl" style="max-width: 480px; margin: 0 auto; padding: 24px; background-color: #FFFFFF; border: 1px solid #DDE3E9; border-radius: 20px; text-align: start;">
        <h1 style="margin: 0 0 16px; font-size: 22px;">{{ __('emails.verify_email.subject') }}</h1>
        <p style="margin: 0 0 16px;">{{ __('emails.verify_email.intro') }}</p>
        <p dir="ltr" style="margin: 0 0 16px; font-size: 32px; font-weight: bold; letter-spacing: 8px; text-align: center;">{{ $code }}</p>
        <p style="margin: 0 0 16px;">{{ __('emails.verify_email.validity', ['minutes' => $minutes]) }}</p>
        <p style="margin: 0; color: #535E7C; font-size: 14px;">{{ __('emails.verify_email.ignore') }}</p>
    </div>
</body>
</html>
