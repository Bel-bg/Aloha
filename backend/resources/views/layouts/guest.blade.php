@props(['titre' => 'Connexion'])

<!DOCTYPE html>
<html lang="fr">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="csrf-token" content="{{ csrf_token() }}">

        <title>{{ $titre }} | {{ config('app.name') }}</title>

        <link rel="preconnect" href="https://fonts.bunny.net">
        <link href="https://fonts.bunny.net/css?family=poppins:400,500,600,700&display=swap" rel="stylesheet" />

        @vite(['resources/css/app.css', 'resources/js/app.js'])
    </head>
    <body class="min-h-screen bg-creme text-encre antialiased">
        <div class="flex min-h-screen flex-col items-center justify-center px-4">
            <img src="{{ asset('logo-aloha.svg') }}" alt="Aloha" class="mb-6 h-14 w-auto">

            <div class="w-full max-w-md rounded-panneau bg-acier p-8">
                <h1 class="mb-6 text-[28px] font-semibold text-creme">{{ $titre }}</h1>

                {{ $slot }}
            </div>

            <p class="mt-6 text-[12px]">Dashboard enseignant. Les étudiants utilisent l'application mobile.</p>
        </div>
    </body>
</html>
