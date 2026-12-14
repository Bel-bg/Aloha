<x-app-layout titre="Anomalies">
    <x-slot name="actions">
        <a href="{{ route('anomalies.index', ['etat' => 'ouvertes']) }}" class="bouton {{ $filtre === 'ouvertes' ? '' : 'bouton-clair' }}">Ouvertes</a>
        <a href="{{ route('anomalies.index', ['etat' => 'traitees']) }}" class="bouton {{ $filtre === 'traitees' ? '' : 'bouton-clair' }}">Traitées</a>
        <a href="{{ route('anomalies.index', ['etat' => 'toutes']) }}" class="bouton {{ $filtre === 'toutes' ? '' : 'bouton-clair' }}">Toutes</a>
    </x-slot>

    <div class="rounded-panneau bg-creme p-0">
        <x-tableau :entetes="['Type', 'Étudiant', 'Détail', 'Détectée le', 'Action']">
            @forelse ($anomalies as $anomalie)
                <tr>
                    <td class="font-medium">{{ $anomalie->type }}</td>
                    <td>{{ $anomalie->user?->name ?? '' }}</td>
                    <td class="text-[12px]">
                        @if ($anomalie->detail)
                            @foreach ($anomalie->detail as $cle => $valeur)
                                {{ $cle }} : {{ is_array($valeur) ? implode(', ', $valeur) : $valeur }}<br>
                            @endforeach
                        @endif
                    </td>
                    <td>{{ $anomalie->created_at?->format('d/m/Y H:i') }}</td>
                    <td>
                        @if ($anomalie->traitee_le)
                            <x-pastille-statut statut="actif" libelle="Traitée" />
                        @else
                            <form method="POST" action="{{ route('anomalies.traiter', $anomalie) }}">
                                @csrf
                                <button type="submit" class="bouton">Marquer traitée</button>
                            </form>
                        @endif
                    </td>
                </tr>
            @empty
                <tr>
                    <td colspan="5" class="text-center">Aucune anomalie.</td>
                </tr>
            @endforelse
        </x-tableau>

        <div class="px-4 pb-4">
            {{ $anomalies->links('components.pagination') }}
        </div>
    </div>
</x-app-layout>
