@if ($paginator->hasPages())
    <nav class="mt-4 flex flex-wrap items-center gap-2 text-[14px]" aria-label="Pagination">
        @if ($paginator->onFirstPage())
            <span class="pastille pastille-neutre">Précédent</span>
        @else
            <a href="{{ $paginator->previousPageUrl() }}" class="pastille pastille-a_l_heure">Précédent</a>
        @endif

        @foreach ($elements as $element)
            @if (is_string($element))
                <span class="px-2">{{ $element }}</span>
            @endif

            @if (is_array($element))
                @foreach ($element as $page => $url)
                    @if ($page == $paginator->currentPage())
                        <span class="pastille pastille-en_retard">{{ $page }}</span>
                    @else
                        <a href="{{ $url }}" class="pastille pastille-neutre">{{ $page }}</a>
                    @endif
                @endforeach
            @endif
        @endforeach

        @if ($paginator->hasMorePages())
            <a href="{{ $paginator->nextPageUrl() }}" class="pastille pastille-a_l_heure">Suivant</a>
        @else
            <span class="pastille pastille-neutre">Suivant</span>
        @endif
    </nav>
@endif
