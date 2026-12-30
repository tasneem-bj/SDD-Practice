{{-- Temporary page: phase 1.6 replaces it with the real dashboard. --}}
@extends('layouts.admin')

@section('title', __('dashboard.title'))

@push('styles')
  <style>
    body { font-family: system-ui, sans-serif; line-height: 1.6; margin: 0; }
    main { max-inline-size: 48rem; margin-inline: auto; padding: 2rem; }
  </style>
@endpush

@section('content')
  <main>
    <h1>{{ __('dashboard.title') }}</h1>
    <p>{{ __('dashboard.under_construction') }}</p>
    <p>{{ __('dashboard.today', ['date' => now()->translatedFormat('j F Y')]) }}</p>
  </main>
@endsection
