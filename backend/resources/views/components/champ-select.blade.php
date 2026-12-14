@props([
    'name',
    'label',
    'options' => [],
    'selected' => null,
    'required' => false,
    'placeholder' => null,
    'multiple' => false,
])

<div>
    <label for="{{ $name }}" class="etiquette">{{ $label }}</label>
    <select
        id="{{ $name }}"
        name="{{ $name }}{{ $multiple ? '[]' : '' }}"
        @if ($required) required @endif
        @if ($multiple) multiple @endif
        {{ $attributes->merge(['class' => 'champ']) }}
    >
        @if ($placeholder)
            <option value="">{{ $placeholder }}</option>
        @endif

        @foreach ($options as $valeur => $libelle)
            <option value="{{ $valeur }}"
                @if ($multiple)
                    @selected(in_array((string) $valeur, array_map('strval', (array) old($name, $selected ?? [])), true))
                @else
                    @selected((string) old($name, $selected) === (string) $valeur)
                @endif
            >{{ $libelle }}</option>
        @endforeach
    </select>
    @error($name)
        <p class="mt-1 text-[12px] font-semibold">{{ $message }}</p>
    @enderror
</div>
