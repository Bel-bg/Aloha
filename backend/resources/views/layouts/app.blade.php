@props(['titre' => 'Tableau de bord'])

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
        <div class="flex min-h-screen">
            <aside class="hidden w-[240px] shrink-0 flex-col bg-acier px-4 py-6 lg:flex">
                <a href="{{ route('dashboard') }}" class="mb-8 block">
                    <img src="{{ asset('logo-aloha.svg') }}" alt="Aloha" class="h-12 w-auto">
                </a>

                <nav class="flex flex-1 flex-col gap-1">
                    @php
                        $liens = [
                            ['route' => 'dashboard', 'motif' => 'dashboard*', 'icone' => 'ph-squares-four', 'libelle' => 'Tableau de bord'],
                            ['route' => 'comptes.index', 'motif' => 'comptes*', 'icone' => 'ph-user-check', 'libelle' => 'Comptes'],
                            ['route' => 'etudiants.index', 'motif' => 'etudiants*', 'icone' => 'ph-users', 'libelle' => 'Étudiants'],
                            ['route' => 'cours.index', 'motif' => 'cours*', 'icone' => 'ph-books', 'libelle' => 'Cours'],
                            ['route' => 'salle.edit', 'motif' => 'salle*', 'icone' => 'ph-map-pin', 'libelle' => 'Salle'],
                            ['route' => 'creneaux.index', 'motif' => 'emploi-du-temps*', 'icone' => 'ph-calendar-blank', 'libelle' => 'Emploi du temps'],
                            ['route' => 'presences.index', 'motif' => 'presences*', 'icone' => 'ph-clipboard-text', 'libelle' => 'Présences'],
                            ['route' => 'verifications.index', 'motif' => 'a-verifier*', 'icone' => 'ph-magnifying-glass', 'libelle' => 'À vérifier'],
                            ['route' => 'pointage-manuel.create', 'motif' => 'pointage-manuel*', 'icone' => 'ph-pencil-simple', 'libelle' => 'Pointage manuel'],
                            ['route' => 'anomalies.index', 'motif' => 'anomalies*', 'icone' => 'ph-warning', 'libelle' => 'Anomalies'],
                            ['route' => 'exports.index', 'motif' => 'exports*', 'icone' => 'ph-download-simple', 'libelle' => 'Exports'],
                        ];
                    @endphp

                    @foreach ($liens as $lien)
                        <a href="{{ route($lien['route']) }}"
                           class="lien-nav {{ request()->is($lien['motif']) ? 'lien-nav-actif' : '' }}">
                            <i class="ph {{ $lien['icone'] }} text-[18px]"></i>
                            {{ $lien['libelle'] }}
                        </a>
                    @endforeach
                </nav>

                <div class="mt-6 border-t border-creme/30 pt-4">
                    <a href="{{ route('profile.edit') }}" class="lien-nav {{ request()->is('profile') ? 'lien-nav-actif' : '' }}">
                        <i class="ph ph-user-circle text-[18px]"></i>
                        {{ auth()->user()->name }}
                    </a>
                    <form method="POST" action="{{ route('logout') }}">
                        @csrf
                        <button type="submit" class="lien-nav w-full text-left">
                            <i class="ph ph-sign-out text-[18px]"></i>
                            Déconnexion
                        </button>
                    </form>
                </div>
            </aside>

            <div class="flex min-w-0 flex-1 flex-col">
                <x-bandeau-titre :titre="$titre">
                    @isset($actions)
                        {{ $actions }}
                    @endisset
                </x-bandeau-titre>

                <main class="flex-1 px-4 py-6 sm:px-8">
                    <x-alerte />

                    {{ $slot }}
                </main>
            </div>
        </div>
    </body>
</html>
