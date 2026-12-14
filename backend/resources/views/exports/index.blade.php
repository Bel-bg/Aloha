<x-app-layout titre="Exports">
    <div class="grid gap-4 lg:grid-cols-2">
        <div class="rounded-panneau bg-clair">
            <h2 class="mb-2 text-[20px] font-semibold">Présences d'une journée</h2>
            <p class="mb-4 text-[12px]">Heure d'arrivée et statut de chaque étudiant, par créneau.</p>

            <form method="GET" action="{{ route('exports.presences.csv') }}" class="space-y-4">
                <div class="grid gap-4 sm:grid-cols-2">
                    <div>
                        <label for="date" class="etiquette">Date</label>
                        <input id="date" name="date" type="date" value="{{ $date }}" class="champ">
                    </div>

                    <div>
                        <label for="cours_id" class="etiquette">Cours</label>
                        <select id="cours_id" name="cours_id" class="champ">
                            <option value="">Tous</option>
                            @foreach ($cours as $element)
                                <option value="{{ $element->id }}">{{ $element->intitule }}</option>
                            @endforeach
                        </select>
                    </div>
                </div>

                <div class="flex flex-wrap gap-2">
                    <button type="submit" class="bouton">
                        <i class="ph ph-file-csv text-[18px]"></i>
                        CSV
                    </button>
                    <button type="submit" formaction="{{ route('exports.presences.pdf') }}" class="bouton bouton-encre">
                        <i class="ph ph-file-pdf text-[18px]"></i>
                        PDF
                    </button>
                </div>
            </form>
        </div>

        <div class="rounded-panneau bg-beige">
            <h2 class="mb-2 text-[20px] font-semibold">Liste des étudiants</h2>
            <p class="mb-4 text-[12px]">Matricule, nom, statut, cours et nombre de pointages.</p>

            <a href="{{ route('exports.etudiants.csv') }}" class="bouton">
                <i class="ph ph-file-csv text-[18px]"></i>
                Télécharger le CSV
            </a>
        </div>
    </div>
</x-app-layout>
