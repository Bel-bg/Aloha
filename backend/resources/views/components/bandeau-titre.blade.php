@props(['titre'])

<header class="relative bg-acier">
    <div class="flex flex-wrap items-center justify-between gap-4 px-4 pb-10 pt-8 sm:px-8">
        <h1 class="text-[28px] font-semibold text-creme sm:text-[40px]">{{ $titre }}</h1>

        @if (trim($slot) !== '')
            <div class="flex flex-wrap items-center gap-2">
                {{ $slot }}
            </div>
        @endif
    </div>

    <svg class="absolute bottom-0 left-0 h-6 w-full" viewBox="0 0 1440 24" preserveAspectRatio="none" aria-hidden="true">
        <path d="M0 24V12c120 0 120 12 240 12S360 0 480 0s120 12 240 12S840 0 960 0s120 12 240 12S1320 0 1440 0v24Z" fill="#FFFAE3"/>
    </svg>
</header>
