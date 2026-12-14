<x-app-layout titre="Pointages à vérifier">
    <div class="rounded-panneau bg-creme p-0">
        <x-tableau :entetes="['Étudiant', 'Cours', 'Date', 'Arrivée', 'Distance', 'Précision', 'Score visage', 'Actions']">
            @forelse ($pointages as $pointage)
                <tr>
                    <td>
                        <span class="font-medium">{{ $pointage->user?->name }}</span>
                        <span class="block text-[12px]">{{ $pointage->user?->matricule }}</span>
                    </td>
                    <td>{{ $pointage->creneau?->cours?->intitule }}</td>
                    <td>{{ $pointage->date?->format('d/m/Y') }}</td>
                    <td>{{ $pointage->heure_arrivee?->format('H:i') }}</td>
                    <td>{{ $pointage->distance_m !== null ? round($pointage->distance_m).' m' : '' }}</td>
                    <td>{{ $pointage->precision_m !== null ? round($pointage->precision_m).' m' : '' }}</td>
                    <td>{{ $pointage->score_visage !== null ? number_format($pointage->score_visage, 2, ',', '') : '' }}</td>
                    <td>
                        <div class="flex flex-wrap gap-2">
                            <form method="POST" action="{{ route('verifications.valider', $pointage) }}">
                                @csrf
                                <button type="submit" class="bouton">Valider</button>
                            </form>
                            <form method="POST" action="{{ route('verifications.refuser', $pointage) }}">
                                @csrf
                                <button type="submit" class="bouton bouton-encre">Refuser</button>
                            </form>
                        </div>
                    </td>
                </tr>
            @empty
                <tr>
                    <td colspan="8" class="text-center">Aucun pointage à vérifier.</td>
                </tr>
            @endforelse
        </x-tableau>
    </div>
</x-app-layout>
