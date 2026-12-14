@props(['statut', 'libelle' => null])

@php
    $libelles = [
        'a_l_heure' => 'À l\'heure',
        'en_retard' => 'En retard',
        'a_verifier' => 'À vérifier',
        'refuse' => 'Refusé',
        'importe' => 'Importé',
        'visage_requis' => 'Visage requis',
        'en_attente' => 'En attente',
        'actif' => 'Actif',
        'suspendu' => 'Suspendu',
        'absent' => 'Absent',
    ];
@endphp

<span class="pastille pastille-{{ $statut }}">
    {{ $libelle ?? ($libelles[$statut] ?? $statut) }}
</span>
