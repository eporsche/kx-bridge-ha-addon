# KX-Bridge

Dieses Add-on betreibt die [KX-Bridge](https://gitea.it-drui.de/viewit/KX-Bridge-Release)
(Anycubic Kobra X – Moonraker Bridge für OrcaSlicer) unter Home Assistant. Es
verwendet das Image `gitea.it-drui.de/viewit/kx-bridge:1.0.0-rc1`.

## Einrichtung

1. Add-on installieren und starten.
2. **Benutzeroberfläche öffnen** (Ingress) oder „In Seitenleiste anzeigen“
   aktivieren. Die UI ist weiterhin auch direkt unter
   `http://<home-assistant-ip>:7125` erreichbar.
3. Drucker über *„+ Add printer“* mit seiner IP-Adresse hinzufügen. Jeder weitere
   Drucker bekommt einen eigenen Port (7126–7130).
4. In OrcaSlicer als Host `<home-assistant-ip>:7125` eintragen, Host Type
   *Moonraker*. OrcaSlicer braucht immer den direkten Port, nicht Ingress.

Die gesamte Konfiguration erfolgt in der Web-UI der Bridge. „Save & Restart“
funktioniert wie gewohnt, das Add-on startet die Bridge selbst neu.

## Ingress

Die UI der Bridge läuft über einen kleinen nginx-Proxy im Add-on in der
Home-Assistant-Oberfläche, inklusive Log-Stream, Kamera und Upload. Bei
mehreren Druckern werden die weiteren Instanzen (Ports 7126–7130) ebenfalls über
Ingress durchgereicht, der Drucker-Wechsel in der UI funktioniert also auch dort.

Der Proxy schreibt die Adressen der UI zur Laufzeit um. Sollte nach einem neuen
Bridge-Build etwas in der Ingress-Ansicht nicht laden, funktioniert die UI
weiterhin über den direkten Port 7125.

## Optionen

| Option | Beschreibung |
| --- | --- |
| `bridge_host_ip` | Optional. LAN-IP des Home-Assistant-Hosts, damit die Bridge im Log ihre korrekte Adresse anzeigt. |

## Daten

Die Konfiguration (`config.ini`, eigene Plugins) liegt im
Add-on-Konfigurationsordner. Im File-Editor oder per Samba ist er unter
`/addon_configs/<id>_kx_bridge/` zu finden. Laufzeitdaten liegen im internen
Add-on-Volume unter `/data/data`. Beides übersteht Neustarts, Neuaufbau und
Updates und ist in Home-Assistant-Backups enthalten.

Bis Version 0.3.0 lag die Konfiguration unter `/data/config`. Beim ersten Start
ab 0.4.0 wird sie automatisch übernommen.

## Drucker-IP ändern

Die Bridge 1.0.0-rc1 übernimmt eine in den UI-Einstellungen geänderte IP nicht,
sobald ein Drucker über *„+ Add printer“* angelegt wurde. Dann gilt die IP aus
der Sektion `[printer_N]` in der `config.ini`. So änderst du sie:

1. `config.ini` im File-Editor unter `/addon_configs/<id>_kx_bridge/` öffnen.
2. In der Sektion des Druckers (`[printer_1]`, `[printer_2]`, …) den Wert
   `printer_ip` anpassen.
3. Das Add-on neu starten.

## Bridge-Version

Das Add-on ist fest auf `kx-bridge:1.0.0-rc1` gepinnt. Neue Bridge-Versionen
kommen als Add-on-Update über den Add-on Store.

## Bekanntes OrcaSlicer-2.5-Problem

Unverändertes OrcaSlicer 2.5 kann den Port eines gespeicherten Moonraker-Druckers
verlieren und Port 80 statt 7125 ansprechen. Abhilfe: in `OrcaSlicer.conf` unter
`local_machines` den Eintrag `"dev_ip"` auf `<home-assistant-ip>:7125` setzen.
Details stehen in Issue #107.
