{{-- Base layout of the admin dashboard. Phase 1.6 adds the assets (@@vite) and the navigation. --}}
<!DOCTYPE html>
<html lang="ar" dir="rtl">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title')</title>
    @stack('styles')
  </head>
  <body>
    @yield('content')
  </body>
</html>
