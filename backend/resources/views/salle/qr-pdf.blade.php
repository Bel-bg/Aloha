<!DOCTYPE html>
<html lang="fr">
    <head>
        <meta charset="utf-8">
        <title>QR de la salle {{ $salle->nom }}</title>
        <style>
            @page { margin: 24px; }
            body { font-family: Helvetica, Arial, sans-serif; font-size: 13px; color: #111111; }
            table { width: 100%; border-collapse: collapse; }
            td { vertical-align: middle; }
            .jeton { padding: 28px 16px 28px 40px; width: 52%; }
            .qr { padding: 16px; width: 48%; text-align: center; }
            .qr img { width: 250px; height: 250px; }
            h1 { font-size: 30px; margin: 0 0 8px 0; }
            .salle { font-size: 20px; font-weight: bold; margin: 0 0 20px 0; }
            .aide { font-size: 13px; line-height: 1.5; margin: 0 0 20px 0; }
            .etiquette { font-size: 10px; text-transform: uppercase; color: #4F7496; margin: 0 0 2px 0; }
            .valeur { font-size: 12px; margin: 0 0 12px 0; }
            .jeton-code { font-size: 11px; word-wrap: break-word; margin: 0; }
            .pied { font-size: 10px; color: #4F7496; margin-top: 18px; }
        </style>
    </head>
    <body>
        <table>
            <tr>
                <td class="jeton">
                    <h1>Pointage Aloha</h1>
                    <p class="salle">{{ $salle->nom }}</p>
                    <p class="aide">
                        Ouvrez l'application Aloha, connectez-vous, puis scannez ce QR code
                        pour pointer votre présence dans cette salle.
                    </p>
                    <p class="etiquette">Coordonnées</p>
                    <p class="valeur">{{ $salle->latitude }}, {{ $salle->longitude }}</p>
                    <p class="etiquette">Rayon accepté</p>
                    <p class="valeur">{{ $salle->rayon_m }} m</p>
                    <p class="etiquette">Jeton de la salle</p>
                    <p class="valeur jeton-code">{{ $salle->qr_token }}</p>
                </td>
                <td class="qr">
                    <img src="{{ $qrDataUri }}" alt="QR de la salle {{ $salle->nom }}">
                </td>
            </tr>
        </table>
        <p class="pied">
            Ce QR identifie la salle. Il ne prouve pas la présence : l'application vérifie aussi
            la position, le visage et l'appareil.
        </p>
    </body>
</html>
