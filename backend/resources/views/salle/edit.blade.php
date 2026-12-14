<x-app-layout titre="Salle">
    <div class="grid gap-4 lg:grid-cols-[1fr_320px]">
        <div class="rounded-panneau bg-clair">
            <h2 class="mb-2 text-[20px] font-semibold">Coordonnées de la salle</h2>
            <p class="mb-4 text-[12px]">
                Clic droit sur le point voulu dans Google Maps, copier les coordonnées, les coller ici.
            </p>

            <form method="POST" action="{{ route('salle.update') }}" class="space-y-4">
                @csrf
                @method('PUT')

                <x-champ name="nom" label="Nom" :value="$salle?->nom" required placeholder="Salle A" />

                <div class="grid gap-4 sm:grid-cols-2">
                    <x-champ name="latitude" label="Latitude" type="number" step="0.0000001" :value="$salle?->latitude" required placeholder="6.3703" />
                    <x-champ name="longitude" label="Longitude" type="number" step="0.0000001" :value="$salle?->longitude" required placeholder="2.3912" />
                </div>

                <x-champ name="rayon_m" label="Rayon accepté (m)" type="number" min="5" max="500" :value="$salle?->rayon_m ?? 40" required />

                <button type="submit" class="bouton">
                    <i class="ph ph-floppy-disk text-[18px]"></i>
                    Enregistrer
                </button>
            </form>
        </div>

        <div class="rounded-panneau bg-creme">
            <h2 class="mb-2 text-[20px] font-semibold">QR de la salle</h2>
            <p class="mb-4 text-[12px]">Le QR encode un jeton fixe. Il identifie la salle, il ne prouve pas la présence.</p>

            @if ($salle)
                <img src="{{ route('salle.qr') }}" alt="QR de la salle {{ $salle->nom }}"
                     class="mx-auto h-56 w-56 bg-creme">

                <p class="mt-3 break-all text-center text-[12px]">{{ $salle->qr_token }}</p>

                <div class="mt-4 flex flex-wrap justify-center gap-2">
                    <a href="{{ route('salle.qr.pdf') }}" class="bouton bouton-clair">
                        <i class="ph ph-download-simple text-[18px]"></i>
                        Télécharger le PDF
                    </a>

                    <form method="POST" action="{{ route('salle.regenerer') }}"
                          onsubmit="return confirm('Régénérer le QR ? L\'ancien ne fonctionnera plus.')">
                        @csrf
                        <button type="submit" class="bouton bouton-encre">Régénérer</button>
                    </form>
                </div>
            @else
                <p class="text-[14px]">Enregistrez d'abord la salle pour obtenir son QR.</p>
            @endif
        </div>
    </div>
</x-app-layout>
