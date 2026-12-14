<x-app-layout titre="Emploi du temps">
    <div class="grid gap-4 lg:grid-cols-[320px_1fr]">
        <div class="rounded-panneau bg-clair">
            <h2 class="mb-4 text-[20px] font-semibold">Nouveau créneau</h2>

            <form method="POST" action="{{ route('creneaux.store') }}" class="space-y-4">
                @csrf

                <x-champ-select name="cours_id" label="Cours" :options="$cours->pluck('intitule', 'id')->all()"
                                placeholder="Choisir un cours" required />

                <x-champ-select name="jour_semaine" label="Jour" :options="$jours" required />

                <div class="grid gap-4 sm:grid-cols-2">
                    <x-champ name="debut" label="Début" type="time" required />
                    <x-champ name="fin" label="Fin" type="time" required />
                </div>

                <x-champ name="tolerance_retard_min" label="Tolérance de retard (min)" type="number" min="0" max="120" value="10" required />

                <button type="submit" class="bouton">
                    <i class="ph ph-plus text-[18px]"></i>
                    Ajouter
                </button>
            </form>
        </div>

        <div class="rounded-panneau bg-creme p-0">
            <x-tableau :entetes="['Jour', 'Début', 'Fin', 'Cours', 'Tolérance', '']">
                @forelse ($creneaux as $creneau)
                    <tr>
                        <td>{{ $jours[$creneau->jour_semaine] ?? $creneau->jour_semaine }}</td>
                        <td>{{ $creneau->heureDebut() }}</td>
                        <td>{{ $creneau->heureFin() }}</td>
                        <td class="font-medium">{{ $creneau->cours?->intitule }}</td>
                        <td>{{ $creneau->tolerance_retard_min }} min</td>
                        <td>
                            <form method="POST" action="{{ route('creneaux.destroy', $creneau) }}"
                                  onsubmit="return confirm('Supprimer ce créneau ?')">
                                @csrf
                                @method('DELETE')
                                <button type="submit" class="bouton bouton-encre">Supprimer</button>
                            </form>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" class="text-center">Aucun créneau.</td>
                    </tr>
                @endforelse
            </x-tableau>
        </div>
    </div>
</x-app-layout>
