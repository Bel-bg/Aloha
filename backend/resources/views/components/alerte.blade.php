@if (session('succes'))
    <div class="mb-4 flex items-center gap-3 rounded-panneau bg-jaune px-4 py-3 text-[14px] font-medium">
        <i class="ph ph-check-circle text-[20px]"></i>
        {{ session('succes') }}
    </div>
@endif

@if ($errors->any())
    <div class="mb-4 rounded-panneau border-[1.5px] border-encre bg-creme px-4 py-3 text-[14px]">
        <p class="mb-1 font-semibold">Le formulaire contient des erreurs.</p>
        <ul class="list-inside list-disc">
            @foreach ($errors->all() as $erreur)
                <li>{{ $erreur }}</li>
            @endforeach
        </ul>
    </div>
@endif
