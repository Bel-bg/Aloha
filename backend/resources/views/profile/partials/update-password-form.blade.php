<section>
    <h2 class="mb-1 text-[20px] font-semibold">Mot de passe</h2>
    <p class="mb-4 text-[12px]">Utilisez un mot de passe long et unique.</p>

    <form method="POST" action="{{ route('password.update') }}" class="space-y-4">
        @csrf
        @method('put')

        <div>
            <label for="current_password" class="etiquette">Mot de passe actuel</label>
            <input id="current_password" name="current_password" type="password" autocomplete="current-password" class="champ">
            @if ($errors->updatePassword->has('current_password'))
                <p class="mt-1 text-[12px] font-semibold">{{ $errors->updatePassword->first('current_password') }}</p>
            @endif
        </div>

        <div>
            <label for="password" class="etiquette">Nouveau mot de passe</label>
            <input id="password" name="password" type="password" autocomplete="new-password" class="champ">
            @if ($errors->updatePassword->has('password'))
                <p class="mt-1 text-[12px] font-semibold">{{ $errors->updatePassword->first('password') }}</p>
            @endif
        </div>

        <div>
            <label for="password_confirmation" class="etiquette">Confirmer le mot de passe</label>
            <input id="password_confirmation" name="password_confirmation" type="password" autocomplete="new-password" class="champ">
        </div>

        <button type="submit" class="bouton bouton-encre">
            <i class="ph ph-lock-simple text-[18px]"></i>
            Changer le mot de passe
        </button>
    </form>
</section>
