# Lernraum 0.3.0 für die technische Erprobung

Stand 17. Dezember 2026. Als Grundlage dienen die sechs vor diesem Auftrag im lokalen Projekt ADS_App verfügbaren Chats einschließlich des archivierten Onboardings. Die fachlichen Aussagen stammen aus den beiden eingefügten Konzeptteilen, den Entwicklungsaufträgen, den Rückmeldungen aus der Erprobung und dem [Lehrplanabgleich](lehrplan-erweiterung.md).

## Entscheidungen aus den Chats

| Chat | Konsequenz für die App |
| --- | --- |
| Entwickle ADS_App-Prototyp | Kurze Wege zur Aufgabe, freiwillige Hilfen und Pausen, Themenwelten, helle und dunkle Anzeige. Die Begleitperson kann Profile verwalten. |
| Alpha-Version für 1.–2. Schulstufe | Kleine Runden für die ersten beiden Stufen bleiben erhalten. Die spätere Erweiterung bezieht auch Stufe 3 und 4 ein. |
| Alpha 0.1 Lernrunde umsetzen | Mathematik und Deutsch sind direkt erreichbar. Bildhilfe und Tipp werden getrennt betrachtet. Mehrere Geschichten und Folgeaufgaben lassen sich ohne Wartezeit öffnen. |
| Grundlagenwerkstätten implementieren | Die installierbare App nutzt die beiden Werkstätten, das Kompetenzmodell und den geschützten Bericht. Die spätere Deutsch-Erweiterung ergänzt den ursprünglichen Mathematik-Schwerpunkt. |
| GitHub-Repository anlegen | Native App und früherer Browser-Prototyp bleiben in getrennten privaten Repositories. Eine öffentliche Lizenzentscheidung steht aus. |
| Erstelle App-Onboarding-Prompt (archiviert) | Der beschriebene Arbeitsablauf betrifft die Mitarbeit am Prototyp. Für die App gelten die Flutter-Prüfungen im nativen Repository. |

## Zum Ausprobieren

1. Ein Lernprofil mit einem Fantasienamen und einer Schulstufe anlegen. Das Üben funktioniert auch ohne Erwachsenenbericht.
2. Unter **Mathematik üben** die gewünschte Stufe und eine Runde auswählen. Die bisherigen Rechenrunden jeder Schulstufe stehen weiter am Anfang. Danach folgen Größen, Geometrie und Daten mit jeweils fünf Aufgaben. In den neuen Runden eine Antwort auswählen und prüfen. Nach zwei Fehlversuchen lässt sich ein ausgearbeitetes Beispiel ansehen.
3. **Deutsch lesen** bietet vier Runden je Schulstufe mit jeweils drei Texten und Fragen. In der Sprachwerkstatt lassen sich Bausteine antippen, verschieben und wieder entfernen. Beim Zerlegen ausgewählter Mengen kann ein sprachlicher Zwischenschritt helfen.
4. Über **Anzeige → Schrift anpassen** die Vorschau verändern. Schriftgröße, Zeilenabstand und Buchstabenabstand gelten geräteweit innerhalb der App. Die Systemvergrößerung bleibt wirksam.
5. Über **Lernbegleiter gestalten** ein Tier und einen Namen auswählen. Nur die vorgegebenen Optionen werden gespeichert. Die Auswahl ist freiwillig und beeinflusst die Bewertung nicht.
6. Im Bereich **Für Begleitpersonen** den Zugang auf dem Gerät einrichten und den Code sicher verwahren. Erst dann werden neue Beobachtungen für den Bericht gespeichert. Für den Verlust des Codes gibt es eine getrennte Wiederherstellungsfunktion.
7. Unter **Bericht verwalten und Profil übertragen** lässt sich der Bericht allein oder das ganze ausgewählte Lernprofil löschen. Die zweite Möglichkeit entfernt nach Bestätigung auch die offenen Übungen und die Begleiterwahl. Bereits exportierte Kopien, Gerätebackups und archivierte Berichte aus einer früheren Einrichtung bleiben davon unberührt. Bei einem Schreibfehler können schon einzelne Daten gelöscht sein. In diesem Fall den Vorgang erneut ausführen.

## Fachliche und technische Grenzen

- Der [Stand von 0.2](abgleich-0.2.md) beschreibt Werkstätten, Sprachvalidierung, adaptive Auswahl und Profiltransfer. Die neuen Auswahlaufgaben erfassen die gewählte Lösung. Sie können weder den Rechenweg noch ein mögliches Raten feststellen. Ein gelöstes Beispiel ist eine Hilfe. Die bisherigen Arbeitsstände behalten ihre Aufgabenkennungen.
- Lehrplanbezug bedeutet hier eine Auswahl konkreter Lerngelegenheiten. Vollständige Stoffabdeckung, fachliche Freigabe und ein wissenschaftlicher Wirksamkeitsnachweis stehen aus. Die Zahlenwerkstatt endet bei 1.000. Die Lautübungen verwenden geschriebene Wörter und optionales Vorlesen. Geprüfte österreichische Tonaufnahmen für die Unterscheidung einzelner Laute fehlen.
- Der Bericht beschreibt Beobachtungen. Er enthält keine Diagnosen und misst keine Bearbeitungszeit. Die Regeln berücksichtigen unterschiedliche Aufgaben, Darstellungen, Hilfen und Übungstage. Der geschützte Verlauf kann die Auswahl nach einem Neustart erst nach Öffnen des Berichts beeinflussen.
- Der [Lernbegleiter](lernhelfer-0.2.1.md) bietet feste Hilfen und optional eine Strategieauswahl durch ein lokal installiertes Modell. Externe KI-Dienste bleiben deaktiviert. Zur [Sprachausgabe](audio-offline.md) gehören geräteabhängige Stimmen.
- Die [Schutzgrenzen](konzept-und-entscheidungen.md) bleiben relevant. Gerätefreigabe, Schlüsselaufbewahrung, Sicherungskopien und der Zugriff auf gemeinsam genutzte Geräte sind vor einem Einsatz zu klären. Unabhängige Sicherheitsprüfung, Prüfung mit echten Hilfsmitteln, pädagogische Evaluation und Produktionssignierung stehen aus.

## Umfang und Beobachtungen

| Schulstufe | Rechenaufgaben | Größen, Geometrie und Daten | Texte mit Fragen |
| --- | ---: | ---: | ---: |
| 1 | 20 | 15 | 12 |
| 2 | 20 | 15 | 12 |
| 3 | 10 | 15 | 12 |
| 4 | 10 | 15 | 12 |

Daneben stehen 27 Aufgaben in der Zahlenwerkstatt und 36 in der Sprachwerkstatt zur Verfügung. Die neuen Sprachaufgaben nutzen die vorhandenen Kompetenzen und Bausteine für Reime, Anlaute, Silben, Wortbildung, Wortarten, Rechtschreibung, Aufträge und Textverständnis. Ausgewählte Aufgaben sind dem Modus **Können zeigen** vorbehalten. Die Aufgaben sind redaktionelle Entwürfe. Der Lehrplanabgleich ersetzt keine fachliche Einzelprüfung.

**Heute geübt** zählt im geöffneten Bericht für den lokalen Kalendertag verschiedene beantwortete Aufgaben. Eine später selbstständig gelöste Aufgabe wird für diesen Tag einmal als selbstständig gewertet. Reines Ausprobieren und Einträge ohne aktuelle Regelversion bleiben außen vor. Die längerfristige Betrachtung nutzt weiterhin die bisherigen Kompetenzregeln.

## Prüfung am 17. Dezember 2026

- Flutter 3.50.3 und Dart 3.14.3. Die festgeschriebenen Abhängigkeiten ließen sich offline auflösen. Formatprüfung für 71 Dart-Dateien und Zeilenlimit erfolgreich. Die statische Analyse meldete 39 Hinweise, darunter 32 zu veralteten Schnittstellen, ohne Fehler oder Warnungen.
- 139 automatisierte Tests bestanden. Dazu gehören die Auswertung der neuen Aufgaben, die Darstellung auf schmalen Bildschirmen, Wiederaufnahme, Hilfenzuordnung, profilbezogene Begleiterwahl, Berichtsgrenzen und die Löschbestätigung bei gleichnamigen Profilen. Beide importierten JSON-Dateien ließen sich aus dem lokalen Prototyp und den Erweiterungen bytegenau reproduzieren.
- Linux-Release für amd64 gebaut, Debian-Paket entpackt und beide enthaltenen Aufgabenkataloge verglichen. Start in einem virtuellen X11-Bildschirm mit isolierten Daten und fiktivem Profil. Die zuvor ausgewählte Eule und die Geometrierunde blieben nach Neustart erhalten. Die Antwort C für das Quadrat wurde angenommen und die nächste Aufgabe angeboten.
- Für diesen Stand gab es keine neue Installation auf dem persönlichen System, keine Builds für Android, iOS, Windows oder macOS und keinen Test auf physischen Mobilgeräten.
