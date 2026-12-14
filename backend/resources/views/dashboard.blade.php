<x-app-layout titre="Pointages du jour">
    <x-slot name="actions">
        <span class="pastille pastille-en_retard">{{ $date->translatedFormat('l j F Y') }}</span>
    </x-slot>

    <div class="grid gap-4 lg:grid-cols-3">
        <div class="rounded-panneau bg-acier p-6 text-creme">
            <p class="text-[14px] font-medium">Pointages enregistrés</p>
            <p class="mt-2 text-[72px] font-semibold leading-none">{{ $total }}</p>
        </div>

        <div class="rounded-panneau bg-clair p-6">
            <p class="text-[14px] font-medium">Comptes à valider</p>
            <p class="mt-2 text-[72px] font-semibold leading-none">{{ $enAttente }}</p>
            <a href="{{ route('comptes.index') }}" class="mt-3 inline-flex items-center gap-2 text-[14px] font-semibold">
                <i class="ph ph-arrow-right text-[16px]"></i>
                Ouvrir les comptes
            </a>
        </div>

        <div class="rounded-panneau bg-jaune p-6">
            <p class="text-[14px] font-medium">Pointages à vérifier</p>
            <p class="mt-2 text-[72px] font-semibold leading-none">{{ $aVerifier }}</p>
            <a href="{{ route('verifications.index') }}" class="mt-3 inline-flex items-center gap-2 text-[14px] font-semibold">
                <i class="ph ph-arrow-right text-[16px]"></i>
                Trancher
            </a>
        </div>
    </div>

    <div class="mt-6 rounded-panneau bg-clair p-4">
        <div class="mb-3 flex flex-wrap items-start justify-between gap-3">
            <div>
                <h2 class="text-[20px] font-semibold">Grille de présences</h2>
                <p class="text-[12px]">
                    Une ligne par étudiant, une colonne par jour, du
                    {{ $grille['debut']->translatedFormat('j M Y') }} au {{ $grille['fin']->translatedFormat('j M Y') }}.
                </p>
            </div>
            <div class="flex flex-wrap items-center gap-3 text-[12px]">
                @foreach ($libellesCouleurs as $couleur => $libelle)
                    <span class="flex items-center gap-1.5">
                        <span class="carre-presence carre-{{ $couleur }}"></span>
                        {{ $libelle }}
                    </span>
                @endforeach
            </div>
        </div>

        @if (count($grille['lignes']) === 0)
            <p class="text-[14px]">Aucun étudiant inscrit à un cours.</p>
        @else
            <div class="overflow-x-auto pb-2">
                <div class="min-w-max">
                    @foreach ($grille['lignes'] as $ligne)
                        <div class="mb-[3px] flex items-center gap-[3px]">
                            <div class="sticky left-0 z-10 w-[170px] shrink-0 truncate bg-clair pr-3 text-[12px] font-medium"
                                 title="{{ $ligne['etudiant']->name }} ({{ $ligne['etudiant']->matricule }})">
                                {{ $ligne['etudiant']->name }}
                            </div>
                            @foreach ($grille['jours'] as $jour)
                                @php $couleur = $ligne['cases'][$jour['cle']]; @endphp
                                <span class="carre-presence carre-{{ $couleur }}"
                                      title="{{ $jour['libelle'] }} : {{ $libellesCouleurs[$couleur] }}"></span>
                            @endforeach
                        </div>
                    @endforeach
                </div>
            </div>
        @endif
    </div>

    <div class="mt-6 grid gap-4 lg:grid-cols-[1fr_280px]">
        <div class="rounded-panneau bg-creme p-0">
            <h2 class="px-4 pt-4 text-[20px] font-semibold">Derniers pointages</h2>

            <x-tableau :entetes="['Étudiant', 'Cours', 'Arrivée', 'Statut']">
                @forelse ($derniers as $pointage)
                    <tr>
                        <td>
                            <span class="font-medium">{{ $pointage->user?->name }}</span>
                            <span class="block text-[12px]">{{ $pointage->user?->matricule }}</span>
                        </td>
                        <td>{{ $pointage->creneau?->cours?->intitule }}</td>
                        <td>{{ $pointage->heure_arrivee?->format('H:i') }}</td>
                        <td><x-pastille-statut :statut="$pointage->statut" /></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="4" class="text-center">Aucun pointage aujourd'hui.</td>
                    </tr>
                @endforelse
            </x-tableau>
        </div>

        <div class="space-y-4">
            <div class="rounded-panneau bg-beige p-4">
                <p class="text-[12px] font-semibold uppercase">À l'heure</p>
                <p class="text-[28px] font-semibold">{{ $aLHeure }}</p>
            </div>
            <div class="rounded-panneau bg-jaune p-4">
                <p class="text-[12px] font-semibold uppercase">En retard</p>
                <p class="text-[28px] font-semibold">{{ $enRetard }}</p>
            </div>
            <div class="rounded-panneau bg-clair p-4">
                <p class="text-[12px] font-semibold uppercase">À vérifier</p>
                <p class="text-[28px] font-semibold">{{ $aVerifier }}</p>
            </div>
            <div class="rounded-panneau bg-encre p-4 text-creme">
                <p class="text-[12px] font-semibold uppercase">Refusés</p>
                <p class="text-[28px] font-semibold">{{ $refuses }}</p>
            </div>
        </div>
    </div>
</x-app-layout>
