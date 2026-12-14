<x-app-layout titre="Pointage manuel">
    <div class="max-w-2xl rounded-panneau bg-clair" x-data="{ cours: '' }">
        <p class="mb-4 text-[12px]">Saisie de secours. Le pointage est tracé comme manuel et rattaché à votre compte.</p>

        <form method="POST" action="{{ route('pointage-manuel.store') }}" class="space-y-4">
            @csrf

            <div>
                <label for="cours_filtre" class="etiquette">Cours</label>
                <select id="cours_filtre" x-model="cours" class="champ">
                    <option value="">Tous les cours</option>
                    @foreach ($cours as $element)
                        <option value="{{ $element->id }}">{{ $element->intitule }}</option>
                    @endforeach
                </select>
            </div>

            <div>
                <label for="creneau_id" class="etiquette">Créneau</label>
                <select id="creneau_id" name="creneau_id" required class="champ">
                    @foreach ($cours as $element)
                        @foreach ($element->creneaux as $creneau)
                            <option value="{{ $creneau->id }}" x-show="cours === '' || cours === '{{ $element->id }}'">
                                {{ $element->intitule }} · {{ \App\Models\Creneau::$jours[$creneau->jour_semaine] }} {{ $creneau->heureDebut() }} - {{ $creneau->heureFin() }}
                            </option>
                        @endforeach
                    @endforeach
                </select>
            </div>

            <x-champ-select name="user_id" label="Étudiant" :options="$etudiants->mapWithKeys(fn ($e) => [$e->id => $e->name.' ('.$e->matricule.')'])->all()"
                            placeholder="Choisir un étudiant" required />

            <div class="grid gap-4 sm:grid-cols-2">
                <x-champ name="date" label="Date" type="date" :value="$date" required />
                <x-champ name="heure" label="Heure d'arrivée" type="time" required />
            </div>

            <button type="submit" class="bouton">
                <i class="ph ph-check text-[18px]"></i>
                Enregistrer
            </button>
        </form>
    </div>
</x-app-layout>
