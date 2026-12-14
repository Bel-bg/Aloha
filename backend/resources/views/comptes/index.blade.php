<x-app-layout titre="Comptes à valider">
    <x-slot name="actions">
        <span class="pastille pastille-neutre">{{ $totalActifs }} actifs</span>
        <span class="pastille pastille-refuse">{{ $totalRefuses }} refusés</span>
    </x-slot>

    <div class="rounded-panneau bg-creme p-0">
        <x-tableau :entetes="['Photo', 'Étudiant', 'Matricule', 'Alerte', 'Actions']">
            @forelse ($comptes as $compte)
                <tr>
                    <td>
                        @if ($compte->photo_enrolement)
                            <img src="{{ route('comptes.photo', $compte) }}" alt="Photo de {{ $compte->name }}"
                                 class="h-16 w-16 rounded-panneau object-cover">
                        @else
                            <span class="flex h-16 w-16 items-center justify-center rounded-panneau bg-beige">
                                <i class="ph ph-user text-[24px]"></i>
                            </span>
                        @endif
                    </td>
                    <td class="font-medium">{{ $compte->name }}</td>
                    <td>{{ $compte->matricule }}</td>
                    <td>
                        @if ($compte->doublonVisage)
                            <span class="pastille pastille-a_verifier">
                                <i class="ph ph-warning text-[14px]"></i>
                                Proche de {{ $compte->doublonVisage->name }}
                            </span>
                        @else
                            <span class="text-[12px]">Aucune</span>
                        @endif
                    </td>
                    <td>
                        <div class="flex flex-wrap gap-2">
                            <form method="POST" action="{{ route('comptes.valider', $compte) }}">
                                @csrf
                                <button type="submit" class="bouton">Valider</button>
                            </form>
                            <form method="POST" action="{{ route('comptes.refuser', $compte) }}">
                                @csrf
                                <button type="submit" class="bouton bouton-encre">Refuser</button>
                            </form>
                            <form method="POST" action="{{ route('comptes.reinitialiser', $compte) }}"
                                  onsubmit="return confirm('Réinitialiser ce compte ? Le mot de passe et le visage seront effacés.')">
                                @csrf
                                <button type="submit" class="bouton bouton-clair">Réinitialiser</button>
                            </form>
                        </div>
                    </td>
                </tr>
            @empty
                <tr>
                    <td colspan="5" class="text-center">Aucun compte en attente de validation.</td>
                </tr>
            @endforelse
        </x-tableau>
    </div>
</x-app-layout>
