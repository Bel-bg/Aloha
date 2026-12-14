<x-guest-layout titre="Connexion">
    <form method="POST" action="{{ route('login') }}" class="space-y-5">
        @csrf

        <div>
            <label for="email" class="etiquette text-creme">Email</label>
            <input id="email" name="email" type="email" value="{{ old('email') }}" required autofocus
                   autocomplete="username"
                   class="w-full border-0 border-b-[1.5px] border-creme bg-transparent px-1 py-2 text-[16px] text-creme placeholder-creme/60 focus:border-creme focus:ring-0">
            @error('email')
                <p class="mt-1 text-[12px] font-semibold text-creme">{{ $message }}</p>
            @enderror
        </div>

        <div>
            <label for="password" class="etiquette text-creme">Mot de passe</label>
            <input id="password" name="password" type="password" required autocomplete="current-password"
                   class="w-full border-0 border-b-[1.5px] border-creme bg-transparent px-1 py-2 text-[16px] text-creme focus:border-creme focus:ring-0">
            @error('password')
                <p class="mt-1 text-[12px] font-semibold text-creme">{{ $message }}</p>
            @enderror
        </div>

        <label class="flex items-center gap-2 text-[14px] text-creme">
            <input type="checkbox" name="remember" class="h-4 w-4 rounded border-creme bg-transparent text-acier focus:ring-creme">
            Se souvenir de moi
        </label>

        <button type="submit" class="bouton-clair bouton w-full justify-center">
            <i class="ph ph-sign-in text-[18px]"></i>
            Se connecter
        </button>
    </form>
</x-guest-layout>
