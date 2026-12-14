<!DOCTYPE html>
<html lang="fr">
    <head>
        <meta charset="utf-8">
        <title>Présences du {{ $date->format('d/m/Y') }}</title>
        <style>
            body { font-family: DejaVu Sans, sans-serif; font-size: 11px; color: #111111; }
            h1 { font-size: 18px; margin-bottom: 4px; }
            p { margin-top: 0; }
            table { width: 100%; border-collapse: collapse; margin-top: 12px; }
            th { background: #4F7496; color: #FFFAE3; text-align: left; padding: 6px; }
            td { padding: 6px; border-bottom: 1px solid #D9E8F6; }
            tr:nth-child(even) td { background: #D9E8F6; }
        </style>
    </head>
    <body>
        <h1>Présences du {{ $date->format('d/m/Y') }}</h1>
        <p>{{ config('app.name') }}</p>

        <table>
            <thead>
                <tr>
                    <th>Cours</th>
                    <th>Créneau</th>
                    <th>Matricule</th>
                    <th>Étudiant</th>
                    <th>Arrivée</th>
                    <th>Statut</th>
                </tr>
            </thead>
            <tbody>
                @foreach ($lignes as $ligne)
                    <tr>
                        <td>{{ $ligne['creneau']->cours?->intitule }}</td>
                        <td>{{ $ligne['creneau']->heureDebut() }} - {{ $ligne['creneau']->heureFin() }}</td>
                        <td>{{ $ligne['etudiant']->matricule }}</td>
                        <td>{{ $ligne['etudiant']->name }}</td>
                        <td>{{ $ligne['pointage']?->heure_arrivee?->format('H:i') }}</td>
                        <td>{{ $ligne['pointage']?->libelleStatut() ?? 'Absent' }}</td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    </body>
</html>
