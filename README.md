# Lernraum

Lernraum ist aus den Erfahrungen einer Familie mit ihren Kindern entstanden. Die kostenlose App unterstützt das Üben von Mathematik und Deutsch in der Volksschule. Wir wollen sie gemeinsam mit Eltern, pädagogischen Fachkräften und Schulen weiterentwickeln.

Die App befindet sich in Erprobung. Hier findest du den Quellcode, die Lerninhalte und den Browser-Prototyp. Die [Website von Lernraum](https://lernraum.schneider-concepts.at/) stellt das Projekt für Familien und Fachkräfte vor.

Für die [pädagogische Erprobung](docs/erprobung/README.md) stehen ein Prüfplan und leere Beobachtungsbögen für den Probelauf mit Erwachsenen bereit. Die Wirksamkeitsprüfung steht noch aus.

## Mitmachen

Welche Aufgabe würde deinem Kind beim Üben helfen? Was fehlt im Unterricht? Schreib uns über das [Kontaktformular](https://lernraum.schneider-concepts.at/kontakt.html) oder [eröffne ein öffentliches Issue](https://github.com/SchneiderConcepts/lernraum/issues/new). Für Änderungen am Code oder den Lerninhalten kannst du einen Pull Request einreichen.

Bitte verwende nur erfundene Lernprofile. Teile keine Namen, Diagnosen, Lernberichte oder Bildschirmfotos mit persönlichen Daten von Kindern. Melde Sicherheitsprobleme vertraulich über das Kontaktformular.

Lernraum wurde von SchneiderConcepts und ivy-sconcepts entwickelt.

## Kosten und Nutzung

Lernraum ist kostenlos. Pädagogische und therapeutische Fachkräfte dürfen die App während bezahlter Arbeit einsetzen, ohne für Lernraum etwas zu verrechnen. Für Code gilt PolyForm Noncommercial 1.0.0, für eigene Inhalte CC BY-NC-SA 4.0. [Lizenzen](LICENSE.md) · [Zusatzerlaubnis](LICENSES/Zusatzerlaubnis.md)

## Bilderbuchansicht für die lokale Erprobung

Über **Profil wechseln** lässt sich ein Kind auswählen oder ein weiteres Profil anlegen. Der Lernpfad beginnt gleich auf der Startseite. Fünf Stationen verbinden Mathematik, Zahlenwerkstatt, Sprachwerkstatt, Lesen und Aufgabenwerkstatt. Über die Weltkugel wählen Kinder eine von zwölf illustrierten Welten. Die kurze Zusatzaufgabe und die Rechengeschichten passen zum gewählten Thema. **Meine Geschichte** zeigt die erreichten Bilder zum Durchblättern. Nach Abschluss eines Pfads startet für dasselbe Profil in einer neuen Welt ein weiterer Durchgang. In der bisherigen Welt bleibt das Ergebnis erhalten. Die Lehrpläne findet eine Begleitperson nach dem Entsperren unter **Im Lehrplan stöbern**. Bei Auswahl des Faches sperrt sich der Bericht wieder.

Über **Hilf mir** gibt der Lernbegleiter einen Tipp zur aktuellen Aufgabe. In der Mathematikrunde bietet er auch die Bildhilfe an. **Übung wechseln** öffnet die Werkstatteinstellungen. Auf schmalen Bildschirmen steht das Reglersymbol für **Übung wechseln** oder **Runde ändern**. In der Zahlenwerkstatt lassen sich zehn Einer bündeln, sobald sie auf der Fläche liegen. In der Sprachwerkstatt lassen sich die Bausteine antippen oder ziehen. In den Lernrunden ist die Auswahl von Schulstufe, Runde und Thema unter **Runde ändern** zusammengefasst.

[Die zwölf Abenteuerwelten und ihre sechs Entwicklungsstufen](docs/dino-pfad.md)

[Lernzeiten, Pausenspiele und neue Übungen ausprobieren](docs/lernzeiten-und-werkstaetten.md)

Installierbare Local-First-App für Android, iOS, Windows, macOS und Linux. Die installierbare App liegt im Hauptverzeichnis. Der [Browser-Prototyp](prototype/README.md) bleibt als eigenständige Referenz unter `prototype/` erhalten.

## Eine Sache nach der anderen

Wähle ein Profil, öffne **Sprache und Anzeige** über das Symbol für Barrierefreiheit und aktiviere **Eine Sache nach der anderen**. Die Auswahl gilt für dieses Profil. Auf der Startseite erscheinen die Lernangebote als Liste. **[Mehr Fächer](docs/mehr-faecher.md)** öffnet neun Bereiche mit jeweils 50 Übungen pro Schulstufe. Bei vielen Aufgaben siehst du zuerst den Auftrag und öffnest mit **Los geht’s** das Material oder die Eingabe. Freies Ausprobieren bleibt direkt zugänglich.

**Weitermachen** führt zur zuletzt verlassenen offenen Runde oder Werkstatt. Beim Zurückgehen bleiben noch ungeprüfte Zahlen und ausgewählte Antworten aus den regulären Runden für die laufende App-Sitzung erhalten. Nach einem Neustart öffnet die App den gespeicherten Aufgabenstand ohne diese Eingaben. [Abläufe zum Ausprobieren](docs/lernzeiten-und-werkstaetten.md#eine-sache-nach-der-anderen)

## Weiterlernen und Gerätewechsel

Bei eingerichtetem Bericht bleiben geplante [Übungsvorschläge](docs/konzept-und-entscheidungen.md#lokale-übungsvorschläge) nach dem Neustart verfügbar. Für schon vorhandene Berichte öffnet eine Begleitperson einmal den aktuellen Bericht jedes Profils, um die bisherigen Beobachtungen einzubeziehen.

Der verschlüsselte Profiltransfer nimmt auch [Abenteuerfortschritt, Münzen und Ausrüstung](docs/dino-pfad.md) mit. Für die Übernahme dieser Angaben muss die Ziel-App die Erweiterung unterstützen. Offene Übungen bleiben auf dem Ausgangsgerät.

## Version 0.9.0 für die lokale Erprobung

Unter **Für Begleitpersonen** den aktuellen Bericht entsperren und das Profil auswählen. Die Übersicht trennt wiederkehrende Schwierigkeiten, einzelne Beobachtungen und mit Hilfe gelöste Aufgaben. Ein Lernbereich lässt sich aufklappen. **Aufgaben ansehen** zeigt die letzte Antwort pro Aufgabe als Ergebnis, **Übung ausprobieren** öffnet eine verfügbare Übung und sperrt den Bericht. Der **Lehrplan nach Schulstufe** zeigt auch noch unbearbeitete Ziele.

Nach einer Neueinrichtung führt **Frühere Berichte öffnen** zur getrennten Leseansicht. Dort das Archiv wählen und den damals gültigen Zugangscode oder den damaligen Wiederherstellungscode eingeben. Die aktuelle Berichtsdatei bleibt unverändert. [Auswertung und Grenzen](docs/konzept-und-entscheidungen.md#lernübersicht-ab-version-09)

## Version 0.8.0 für die lokale Erprobung

Ein Profil der ersten Schulstufe wählen. Unter **Mathematik im Lehrplan → Operationen → Dazulegen und wegnehmen** startet der gesprochene Auftrag zur Steine-Aufgabe. Die zweite Aufgabe zeigt die Vögel auf dem Dach. Die Lautsprecher spielen Texte erneut ab. Mit dem Häkchen lässt sich die Antwort prüfen. Unter **Sprache und Anzeige** stehen die Hörprobe, die Automatik für andere Schulstufen und **Eine Sache nach der anderen** zur Wahl.

Unter Linux richtet eine erwachsene Person die optionale deutsche Offline-Stimme mit `bash tools/setup-linux-voice.sh` ein. Die Einrichtung braucht Internet. Beim Üben arbeitet die Stimme lokal. [Anleitung und Grenzen](docs/audio-offline.md)

Die Lehrplanansicht enthält 400 Aufgaben zu 80 Zielen. Die [neun Arbeitspakete](docs/lernwege-0.8.md) beschreiben die Prüfungen und die noch ausstehende unabhängige Abnahme. [Fachliche Grundlagen](docs/fachgrundlagen-0.8.md)

## Version 0.7.1 für die lokale Erprobung

Tier und Name lassen sich auf der Startseite über **Lernbegleiter gestalten** ändern. In Runden und Werkstätten öffnet der Lernbegleiter nur die Hilfen zur Aufgabe.

## Version 0.7.0 für die lokale Erprobung

Unter **Mathematik im Lehrplan** und **Deutsch im Lehrplan** führt „Andere Wege entdecken“ zu freiwilligen Beispielen. In der 2. Schulstufe etwa zeigt **Hunderter, Zehner und Einer → Tauschen**, wie aus zehn Zehnern ein Hunderter wird. Die ursprüngliche Eingabe bleibt beim Zurückkehren erhalten. Nach der Lösung führt „Jetzt selbst ausprobieren“ zu einer neuen Aufgabe mit Begründung.

Für 80 Lernziele der 1. bis 4. Schulstufe stehen 228 Beispiele und 122 Anwendungen bereit. Für offene Arbeiten gibt es Selbstkontrolle und Gesprächsimpulse. Die Bedienung ist deutsch und türkisch, die fachlichen Inhalte sind deutsch. Pädagogische Erprobung und vollständige Geräteprüfungen stehen aus.

[Beispiele, Anpassungsregeln und Grenzen](docs/lernwege-0.7.md) · [Umsetzungsplan](docs/konzeptumsetzung.md)

## Version 0.6.0 für die lokale Erprobung

Über das Symbol für Barrierefreiheit rechts oben lässt sich **Sprache und Anzeige** bereits vor dem Anlegen des ersten Profils öffnen. Deutsch (Österreich) und Türkisch sind für Bedienung, Tipps und Begleitbereich getrennt wählbar. Unterricht, Lehrplan und Vorlesestimme bleiben deutsch. Die App merkt Schrift, Abstände, Kontrast, Bewegung und Erscheinungsbild je Profil.

In der **Zahlenwerkstatt → Ausprobieren → Punktemuster entdecken** lassen sich kleine und gruppierte Mengen in Ruhe ansehen, verdecken und als Text lesen. „Meine Dinge“ würdigt auch das Weiterarbeiten nach einer Schwierigkeit. Die türkischen Texte sind zur Erprobung vorgesehen. Auf den Zielgeräten stehen weitere Prüfungen mit Hilfstechnologien aus.

[Umsetzungsplan und Stand aller Konzeptbereiche](docs/konzeptumsetzung.md) · [Prüfplan für Barrierefreiheit](docs/barrierefreiheit.md) · [Quellen und Entscheidungen der 18 Projektchats](docs/originalchats-abgleich.md)

## Version 0.5.0 für die lokale Erprobung

Unter **Im Lehrplan stöbern** stehen je 120 zusätzliche Mathematik- und Deutschaufgaben bereit. Die Zuordnung umfasst 40 Kompetenzbeschreibungen je Fach und die 37 Anwendungsbereiche für Deutsch. Zum Ausprobieren die Schulstufe und dann ein Thema wählen. Geschlossene Aufgaben lassen sich in der App prüfen. Praktische Tätigkeiten, Gespräche und eigene Texte haben Prüfschritte zur Selbstkontrolle.

Die Zahlenwerkstatt stellt das Bündeln mit räumlichen Würfeln und gefüllten Schachteln dar. Bis 1.000 gibt es zusätzlich Dienes-Material. Breitere Abstände und größere Schaltflächen erleichtern die Auswahl.

[Lernwege und Prüfstand](docs/lernwege-0.5.md) · [Lehrplanziele nach Schulstufe](docs/lehrplan-ziele.md)

## Version 0.4.0 für die lokale Erprobung

Unter **Meine Dinge** können Kinder ihren Platz gestalten, Münzen einlösen, ein Thema für Rechengeschichten wählen und Erfolgssymbole ausblenden. Neben den regulären Runden gibt es gezielte Übungen. Begleitpersonen können im geschützten Bericht Zehnerübergang und Rechengeschichten getrennt betrachten, eine passende Übung öffnen und die verwendeten Quellen nachlesen.

[Alle 18 Projektchats](docs/originalchats-abgleich.md) · [Umsetzung, Tests und offene Punkte](docs/umsetzung-0.4.md) · [Lernstandsregeln](docs/evaluation.md) · [Wissenskatalog](docs/wissenskatalog.md) · [Lokaler Lernbegleiter](docs/ki-sicherheit-0.4.md)

## Version 0.3.0

In jeder Schulstufe gibt es drei weitere Mathematikrunden zu Größen, Geometrie und Daten. Hinzu kommen zwölf Lesetexte und zwölf Aufgaben in der Sprachwerkstatt. Der geschützte Bericht trennt die heutige Übung vom längerfristigen Lernstand. Unter **Anzeige → Schrift anpassen** lassen sich Schriftgröße und Abstände einstellen. Der Lernbegleiter bekommt auf Wunsch ein Tier und einen Fantasienamen. [Anleitung und Konzeptabgleich](docs/konzeptabgleich-0.3.md) · [Lehrplanbezug](docs/lehrplan-erweiterung.md)

## Version 0.2.2

Bei verlorenem Zugangscode führt **Für Begleitpersonen → Erwachsenenbereich neu einrichten** nach Gerätebestätigung zu einem neuen Code. Profile und offene Übungen bleiben bestehen. Die bisherigen Berichte bleiben verschlüsselt auf dem Gerät. Der neue Code gilt für Beobachtungen ab der Neueinrichtung. Wenn ein Wiederherstellungscode vorliegt, erhält **Zugang wiederherstellen** den Zugriff auf den bisherigen Bericht. [Konzept, Datenflüsse und Schutzgrenzen](docs/konzept-und-entscheidungen.md)

## Version 0.2.1

- In der Sprachwerkstatt prüft „Ausprobieren“ die Antwort direkt im Spiel. Rechensprünge und Stellenwert-Schachteln machen auch größere Mengen sichtbar.
- Das Menü „Anzeige“ bietet Hell, Dunkel und die Geräteeinstellung. Der Lernbegleiter zeigt aufgabenbezogene Offline-Tipps. Eine optionale lokale Modell-API und ihre Tageslimits lassen sich im Erwachsenenbereich einstellen. [Lernbegleiter und Anzeige](docs/lernhelfer-0.2.1.md)
- Unter Linux steht optional eine offline laufende Piper-Stimme zur Verfügung. [Offline-Vorlesen einrichten](docs/audio-offline.md)
- Unter **Für Begleitpersonen → Profil auswählen → Schulstufe ändern** die passende Schulstufe (1 bis 4) wählen und **Speichern** drücken. Berichte und Einstellungen bleiben erhalten. Angefangene Übungen lassen sich bei einer Rückkehr zur jeweiligen Schulstufe fortsetzen.
- Im entsperrten Erwachsenenbereich kann die Begleitperson den Zugangscode ändern und einen getrennten Wiederherstellungscode einrichten.

## Inhalt der App

- Vom Startbildschirm führen „Mathematik üben“ und „Deutsch lesen“ zu 120 regulären Mathematikaufgaben und 48 Texten mit Fragen. 32 zusätzliche Rechenaufgaben stehen zum gezielten Üben bereit. Stufen und Runden sind frei wählbar.
- Zahlenwerkstatt, Sprachwerkstatt und Aufgabenwerkstatt sind direkt erreichbar. Die Modi „Üben“ und „Können zeigen“ sind über die Lernmodus-Auswahl erreichbar.

- 56 Aufgaben in der Zahlenwerkstatt bis zur Million. Bündeln und Entbündeln per Ziehen oder Schaltfläche, Rückgängig und lokale Hinweise.
- 37 Sprachaufgaben zu Buchstaben, Silben, Sätzen, Lesen und Arbeitsaufträgen. Neun davon lassen sich in der Aufgabenwerkstatt mit eigenem Zwischenstand üben. Gezielte Aufgaben akzeptieren mehrere fachlich gültige Antworten.
- Vier Lernmodi, freiwillige Grundlagenangebote und vier Verbindungen vom Zerlegen zum Sprachtraining mit Rückkehr.
- Mehrere lokale Profile mit Fantasiename und Schulstufe. Kinder sehen die Aufgaben, Hilfen und Rückmeldungen zum Weiterüben. Der lokale Pausentimer berücksichtigt Änderungen der Schulstufe. Lerntempo und Bearbeitungszeit fließen nicht in die Bewertung ein.
- Separater Bereich für Begleitpersonen. Die Kindersitzung kann Lernbeobachtungen verschlüsselt ablegen. Ein automatisch erzeugter Zugangscode öffnet den Leseschlüssel. Ab Version 0.9.1 sperrt sich der Bericht beim Schließen, beim Ausblenden und nach drei Minuten ohne Bedienung. Am Desktop verdeckt ein kurzer Fokuswechsel den Bericht. Nach 30 Sekunden ohne Fensterfokus sperrt er sich. Auf Mobilgeräten sperrt er sich bereits bei Fokusverlust. Ohne eingerichteten Zugang speichert die App keine Leistungsbeobachtungen.

Vor dem Testen ein fiktives Lernprofil anlegen. Eine Begleitperson bestätigt die Ersteinrichtung mit einer Gerätefreigabe und verwahrt den Code sicher. Auf Linux sind pkexec und ein aktiver Polkit-Agent erforderlich. Die Freigabe muss der erwachsenen Person vorbehalten sein. Der getrennte Wiederherstellungscode erhält den Bericht beim Wechsel auf einen neuen Zugangscode. Wurde vorher keiner eingerichtet, bleibt ein Bericht mit verlorenem Zugangscode verschlüsselt. [Konzept, Datenflüsse und Schutzgrenzen](docs/konzept-und-entscheidungen.md)

## Lokal entwickeln

Flutter 3.50.3 und die unter [Flutter-Plattformen](https://docs.flutter.dev/platform-integration) beschriebenen Werkzeuge für das Zielsystem verwenden.

```sh
flutter pub get --enforce-lockfile
python3 tool/generate_messages.py --check
python3 tool/check_native_boundaries.py
flutter analyze --no-fatal-infos
flutter test
flutter run -d linux
flutter build linux --release
bash tools/package-linux.sh
```

Die CI baut Linux als Debian-Paket, Android als Test-APK, Windows als Installer und macOS als Disk-Image. Für iOS erzeugt sie einen Simulator-Build und ein unsigniertes Geräte-Bundle. Installation des Geräte-Bundles und Store-Freigaben setzen die zugehörigen Signierungsdaten voraus. Die Dart-Abhängigkeiten werden bei Änderungen und im vorgesehenen täglichen Prüflauf auf gemeldete Schwachstellen geprüft.

Die Version dient der technischen Erprobung. Die [Umsetzung und Grenzen](docs/abgleich-0.2.md) beschreiben unter anderem die Zwischenstände, den verschlüsselten Profiltransfer, das Löschen eines Profilberichts und die offene Geräteprüfung. Die [fachliche Dokumentation](docs/fachpruefung.md) unterscheidet den Quellenabgleich von der ausstehenden pädagogischen Freigabe.
