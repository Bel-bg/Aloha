@props(['valeur' => 0, 'libelle' => null])

<div class="flex items-center gap-3">
    <span class="flex h-16 w-16 items-center justify-center rounded-full bg-acier text-[16px] font-semibold text-creme">
        {{ rtrim(rtrim(number_format((float) $valeur, 1, ',', ''), '0'), ',') }}%
    </span>
    @if ($libelle)
        <span class="text-[14px] font-medium">{{ $libelle }}</span>
    @endif
</div>
