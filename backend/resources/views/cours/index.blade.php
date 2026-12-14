<x-app-layout titre="Cours">
    <div class="grid gap-4 lg:grid-cols-[320px_1fr]">
        <div class="rounded-panneau bg-clair">
            <h2 class="mb-4 text-[20px] font-semibold">Nouveau cours</h2>

            <form method="POST" action="{{ route('cours.store') }}" class="space-y-4">
                @csrf

                <x-champ name="intitule" label="Intitulé" required placeholder="Flutter" />

                <x-champ-select name="salle_id" label="Salle" :options="$salles->pluck('nom', 'id')->all()"
                                placeholder="Aucune salle" />

                <button type="submit" class="bouton">
                    <i class="ph ph-plus text-[18px]"></i>
                    Créer
                </button>
            </form>
        </div>

        <div class="space-y-4">
            @forelse ($cours as $element)
                <div class="rounded-panneau bg-creme p-0">
                    <div class="flex flex-wrap items-center justify-between gap-2 px-4 pt-4">
                        <div>
                            <h2 class="text-[20px] font-semibold">{{ $element->intitule }}</h2>
                            <p class="text-[12px]">
                                {{ $element->salle?->nom ?? 'Aucune salle' }} ·
                                {{ $element->etudiants_count }} étudiant(s) ·
                                {{ $element->creneaux->count() }} créneau(x)
                            </p>
                        </div>

                        <form method="POST" action="{{ route('cours.destroy', $element) }}"
                              onsubmit="return confirm('Supprimer ce cours ?')">
                            @csrf
                            @method('DELETE')
                            <button type="submit" class="bouton bouton-encre">Supprimer</button>
                        </form>
                    </div>

                    <form method="POST" action="{{ route('cours.inscrire', $element) }}" class="flex flex-wrap items-end gap-3 px-4 py-4">
                        @csrf

                        <div class="min-w-[240px] flex-1">
                            <label for="user_ids_{{ $element->id }}" class="etiquette">Inscrire des étudiants</label>
                            <select id="user_ids_{{ $element->id }}" name="user_ids[]" multiple size="4" class="champ">
                                @foreach ($etudiants as $etudiant)
                                    <option value="{{ $etudiant->id }}" @selected($element->etudiants->contains($etudiant->id))>
                                        {{ $etudiant->name }} ({{ $etudiant->matricule }})
                                    </option>
                                @endforeach
                            </select>
                        </div>

                        <button type="submit" class="bouton bouton-clair">Inscrire</button>
                    </form>
                </div>
            @empty
                <div class="rounded-panneau bg-creme p-6">Aucun cours. Créez le premier à gauche.</div>
            @endforelse
        </div>
    </div>
</x-app-layout>
