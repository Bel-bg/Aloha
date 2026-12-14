<x-app-layout titre="Étudiants">
    <div class="grid gap-4 lg:grid-cols-[320px_1fr]">
        <div class="rounded-panneau bg-clair">
            <h2 class="mb-4 text-[20px] font-semibold">Import CSV</h2>
            <p class="mb-4 text-[12px]">Deux colonnes : matricule, nom. Les doublons de matricule sont signalés, pas écrasés.</p>

            <form method="POST" action="{{ route('etudiants.import') }}" enctype="multipart/form-data" class="space-y-4">
                @csrf

                <div>
                    <label for="fichier" class="etiquette">Fichier CSV</label>
                    <input id="fichier" name="fichier" type="file" accept=".csv,text/csv" required
                           class="w-full text-[14px]">
                </div>

                <x-champ-select name="cours_id" label="Inscrire au cours" :options="$cours->pluck('intitule', 'id')->all()"
                                placeholder="Aucun cours" />

                <button type="submit" class="bouton">
                    <i class="ph ph-upload-simple text-[18px]"></i>
                    Importer
                </button>
            </form>
        </div>

        <div class="rounded-panneau bg-creme p-0">
            <form method="GET" action="{{ route('etudiants.index') }}" class="flex flex-wrap items-end gap-4 px-4 pt-4">
                <div class="min-w-[200px] flex-1">
                    <label for="recherche" class="etiquette">Recherche</label>
                    <input id="recherche" name="recherche" type="search" value="{{ $recherche }}"
                           placeholder="Nom ou matricule" class="champ">
                </div>

                <div class="min-w-[160px]">
                    <label for="statut" class="etiquette">Statut</label>
                    <select id="statut" name="statut" class="champ">
                        <option value="">Tous</option>
                        @foreach ($statuts as $valeur)
                            <option value="{{ $valeur }}" @selected($statut === $valeur)>{{ $valeur }}</option>
                        @endforeach
                    </select>
                </div>

                <button type="submit" class="bouton bouton-clair">Filtrer</button>
            </form>

            <x-tableau :entetes="['Matricule', 'Nom', 'Statut', 'Pointages']">
                @forelse ($etudiants as $etudiant)
                    <tr>
                        <td>{{ $etudiant->matricule }}</td>
                        <td class="font-medium">{{ $etudiant->name }}</td>
                        <td><x-pastille-statut :statut="$etudiant->statut" /></td>
                        <td>{{ $etudiant->pointages_count }}</td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="4" class="text-center">Aucun étudiant.</td>
                    </tr>
                @endforelse
            </x-tableau>

            <div class="px-4 pb-4">
                {{ $etudiants->links('components.pagination') }}
            </div>
        </div>
    </div>
</x-app-layout>
