<x-app-layout titre="Profil">
    <div class="grid gap-4 lg:grid-cols-2">
        <div class="rounded-panneau bg-clair">
            @include('profile.partials.update-profile-information-form')
        </div>

        <div class="rounded-panneau bg-beige">
            @include('profile.partials.update-password-form')
        </div>
    </div>
</x-app-layout>
