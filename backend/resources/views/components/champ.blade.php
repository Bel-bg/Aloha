@props([
    'name',
    'label',
    'type' => 'text',
    'value' => null,
    'required' => false,
    'placeholder' => null,
    'step' => null,
    'min' => null,
    'max' => null,
    'autocomplete' => null,
])

<div>
    <label for="{{ $name }}" class="etiquette">{{ $label }}</label>
    <input
        id="{{ $name }}"
        name="{{ $name }}"
        type="{{ $type }}"
        value="{{ old($name, $value) }}"
        placeholder="{{ $placeholder }}"
        @if ($required) required @endif
        @if ($step !== null) step="{{ $step }}" @endif
        @if ($min !== null) min="{{ $min }}" @endif
        @if ($max !== null) max="{{ $max }}" @endif
        @if ($autocomplete) autocomplete="{{ $autocomplete }}" @endif
        {{ $attributes->merge(['class' => 'champ']) }}
    >
    @error($name)
        <p class="mt-1 text-[12px] font-semibold">{{ $message }}</p>
    @enderror
</div>
