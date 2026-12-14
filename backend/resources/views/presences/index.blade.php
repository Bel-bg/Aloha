<x-app-layout titre="Présences">
    <x-slot name="actions">
        <a href="{{ route('exports.presences.csv', ['date' => $date->toDateString(), 'cours_id' => $coursId]) }}" class="bouton bouton-clair">
            <i class="ph ph-file-csv text-[18px]"></i>
            CSV
        </a>
        <a href="{{ route('exports.presences.pdf', ['date' => $date->toDateString(), 'cours_id' => $coursId]) }}" class="bouton">
            <i class="ph ph-file-pdf text-[18px]"></i>
            PDF
        </a>
    </x-slot>

    <form method="GET" action="{{ route('presences.index') }}" class="mb-4 flex flex-wrap items-end gap-4 rounded-panneau bg-clair p-4">
        <div class="min-w-[180px]">
            <label for="date" class="etiquette">Date</label>
            <input id="date" name="date" type="date" value="{{ $date->toDateString() }}" class="champ">
        </div>

        <div class="min-w-[200px]">
            <label for="cours_id" class="etiquette">Cours</label>
            <select id="cours_id" name="cours_id" class="champ">
                <option value="">Tous</option>
                @foreach ($cours as $element)
                    <option value="{{ $element->id }}" @selected((string) $coursId === (string) $element->id)>{{ $element->intitule }}</option>
                @endforeach
            </select>
        </div>

        <button type="submit" class="bouton">Afficher</button>
    </form>

    <div class="rounded-panneau bg-creme p-0">
        <x-tableau :entetes="['Cours', 'Créneau', 'Matricule', 'Étudiant', 'Heure d\'arrivée', 'Statut', 'Source']">
            @forelse ($lignes as $ligne)
                <tr>
                    <td>{{ $ligne['creneau']->cours?->intitule }}</td>
                    <td>{{ $ligne['creneau']->heureDebut() }} - {{ $ligne['creneau']->heureFin() }}</td>
                    <td>{{ $ligne['etudiant']->matricule }}</td>
                    <td class="font-medium">{{ $ligne['etudiant']->name }}</td>
                    <td>{{ $ligne['pointage']?->heure_arrivee?->format('H:i') ?? '' }}</td>
                    <td>
                        <x-pastille-statut :statut="$ligne['pointage']?->statut ?? 'absent'" />
                    </td>
                    <td>{{ $ligne['pointage']?->source ?? '' }}</td>
                </tr>
            @empty
                <tr>
                    <td colspan="7" class="text-center">Aucun créneau pour cette date.</td>
                </tr>
            @endforelse
        </x-tableau>
    </div>
</x-app-layout>
