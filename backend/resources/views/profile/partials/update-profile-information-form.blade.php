<section>
    <h2 class="mb-1 text-[20px] font-semibold">Informations du compte</h2>
    <p class="mb-4 text-[12px]">Nom et email de connexion au dashboard.</p>

    <form method="POST" action="{{ route('profile.update') }}" class="space-y-4">
        @csrf
        @method('patch')

        <x-champ name="name" label="Nom" :value="$user->name" required autocomplete="name" />
        <x-champ name="email" label="Email" type="email" :value="$user->email" required autocomplete="username" />

        <button type="submit" class="bouton">
            <i class="ph ph-floppy-disk text-[18px]"></i>
            Enregistrer
        </button>
    </form>
</section>
