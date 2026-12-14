@props(['entetes' => []])

<div class="overflow-x-auto">
    <table class="tableau">
        <thead>
            <tr>
                @foreach ($entetes as $entete)
                    <th scope="col">{{ $entete }}</th>
                @endforeach
            </tr>
        </thead>
        <tbody>
            {{ $slot }}
        </tbody>
    </table>
</div>
