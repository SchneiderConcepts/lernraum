# Lernraum 0.4.0 für die lokale Erprobung

Der [Abgleich der 18 Originalchats](originalchats-abgleich.md) dokumentiert die Quellen und die fehlende Passage. Vergleichsbasis ist das Quellarchiv 0.3.0. Die Versionsnummer kennzeichnet den lokalen Entwicklungsstand. Eine geschlossene Studie oder öffentliche Freigabe hat damit noch nicht begonnen.

## Was sich gegenüber 0.3 geändert hat

| Bereich und Kapitel | Bisher | Jetzt ausprobieren |
| --- | --- | --- |
| Lernen und Motivation (1, 2, 6, 8) | Profil, Tier und Name, kurze Runden, Pausen | Unter **Meine Lernwelt** ein Thema und eine Gestaltung auswählen. Aufgaben mit passenden Rechengeschichten in allen vier Schulstufen ausprobieren. Die erste eigene Strategie oder Pause kann eine Entdeckung sein. Symbole lassen sich ausblenden. Kein Tageszwang, keine Rangliste. |
| Lernbegleiter (1, 3, 12) | Tipp, Beispiel, optionales lokales Modell | Beim Begleiter den ersten Schritt planen, die eigene Antwort überprüfen oder eine Pause überlegen. Der lokale Modellprozess benötigt nach einem Neustart eine neue Freigabe. Die App akzeptiert genau fünf vorbereitete Strategien und verwendet bei Ausfall ihre eigenen Hilfen. [Daten und Tests](ki-sicherheit-0.4.md) |
| Übungsauswahl (9, 10) | Reguläre Runden, Angebote nach Fehlern, getrennte Tagesansicht | Zu einer Kompetenz üben. 16 weitere Subtraktionen mit Zehnerübergang und je acht Multiplikationen und Divisionen ergänzen die regulären Runden. Eine spätere Wiederholung ist freiwillig. [Beobachtungsregeln](evaluation.md) |
| Begleitpersonen (9, 10) | Verlauf und Hilfen im verschlüsselten Bericht | Stärken und wiederkehrende Schwierigkeiten an verschiedenen Aufgaben und Tagen betrachten. Subtraktion mit Zehnerübergang und als Geschichte getrennt ansehen. Beide Merkmale können zugleich vorkommen. Eine Übung aus dem Bericht öffnet sich ohne Zugriff auf den Bericht. |
| Wissen (11) | Lehrplanbezug in Projektdokumenten | Unter **Lehrplan und Wissen** Zuordnungen, Quellen, Prüfstand und Hintergrundartikel lesen. Die beiden RIS-Dokumente werden außerhalb der App geprüft. Ein signierter Import setzt einen beim Bau hinterlegten öffentlichen Schlüssel voraus. Das lokale Testpaket hat keinen solchen Schlüssel. [Verfahren und Grenzen](wissenskatalog.md) |
| Profile (4, 5, 6) | Lokale Profile, verschlüsselter Bericht und Dateitransfer | Die persönlichen Einstellungen zum Begleiter und zur Lernwelt werden beim verschlüsselten Transfer berücksichtigt. Profilwahl, offene Übungen und Personalisierung bleiben auf dem gemeinsam genutzten Gerät zugänglich. Die Profilauswahl ist keine Zugriffssperre. |
| Evaluation (15, 19) | Lernbeobachtungen in der App | Die [Prüfanleitung](erprobung-0.4.md) trennt technische Tests von unabhängiger Beobachtung, Transfer und späterem Behalten. Es gibt keine automatische Studienerfassung. |

Die Profilstufe und das Niveau der Aufgabe sind getrennt. Wer in der vierten Schulstufe Grundlagen der ersten wiederholt, behält die Ansprache für die vierte Stufe. Die Einteilung in zwei Gruppen ist eine Gestaltungsentscheidung. Die Stufen 1 und 2 erhalten kürzere Planungsfragen und mehr Platz in der Lernwelt. Für die Stufen 3 und 4 gibt es Reflexionsfragen und ein dezenteres Erfolgssymbol. Ein Geburtsdatum ist dafür unnötig.

## So lassen sich die Werkstätten prüfen

1. **Zahlenwerkstatt** öffnen und im freien Modus zehn Einer hinzufügen. Bei ausgeschalteter Automatik das Bündel in das Zehnerfeld ziehen oder **10 Einer bündeln** wählen. Die Zehnerschachtel wieder öffnen. Mit **Rückgängig** den vorherigen Zustand herstellen. Bei eingeschalteter Automatik wird beim Hinzufügen des zehnten Einers gebündelt.
2. Zwischen Schachteln, Mengenfeld, Zahlenstrahl, Stellenwerten und symbolischer Darstellung wechseln. Große Mengen werden zusammengefasst. In bewerteten Aufgaben bleiben Darstellungen ausgeblendet, die das Ergebnis verraten könnten.
3. Die Zahlenwerkstatt enthält nun 56 statt 27 Aufgaben. Neu sind unter anderem Vorgänger und Nachfolger, Vergleiche, Zahlenfolgen, volle Zehner und Hunderter sowie Aufgaben bis eine Million. Vier neue Kompetenzzuordnungen verbinden diese Übungen mit dem Stellenwertsystem. Der Wissenskatalog enthält 32 Einträge für beide Fächer.
4. Eine Rechengeschichte mit gewähltem Thema öffnen. Über **Geschichte Schritt für Schritt lesen** zuerst die Frage, dann die Handlung auswählen. Die Rückkehr erhält den Eingabeentwurf. Die Hilfe wird als solche erfasst. Eine falsche Teilauswahl ergibt keine Mathematikbewertung.
5. Über die Systemeinstellungen hohen Kontrast oder reduzierte Bewegung wählen. Die App passt Farben, Seitenwechsel und aufklappbare Bereiche an. In der Rechenrunde und der Zahlenwerkstatt können die Aufträge bei verfügbarer [Gerätestimme](audio-offline.md) vorgelesen werden.
6. **Aufgabenwerkstatt** direkt am Start öffnen. Neun der Sprachaufgaben stehen hier fächerübergreifend zur Verfügung. Beim Stift und dem Becher auf Stufe 1 muss das Kind eine Zusatzinformation von zwei Handlungen unterscheiden. Bei den Würfeln auf Stufe 2 bleiben Farbe, Anzahl und Behälter wichtig. Der Originalauftrag bleibt über den Bausteinen verfügbar. Der Zwischenstand wird je Profil getrennt von der Sprachwerkstatt gespeichert.

## Didaktische und technische Entscheidungen

Die späteren Werkstattaufträge ergänzen den ursprünglich auf Mathematik begrenzten Umfang um Deutsch. Die 48 Lesetexte und 37 Sprachaufgaben decken ausgewählte Beispiele für Laute, Buchstaben, Silben, Wörter, Sätze, Rechtschreibung, Grammatik, Lesen, Geschichten und Arbeitsaufträge ab. Bausteine können angetippt, gezogen, umgeordnet und zurückgenommen werden. Vier Verknüpfungen führen aus dem Zerlegen einer Zahl zu einem sprachlichen Zwischenschritt und wieder zurück. Die Aufgaben verwenden je nach Lernziel exakte oder normalisierte Reihenfolgen, mehrere Varianten, Wortlisten, Satzstruktur oder eine feste Satzzeichenregel. Freie Geschichten werden nicht automatisch bewertet.

Die App nutzt die vorhandenen Flutter-Ansichten, Controller, lokalen Speicher und Beobachtungsregeln. In `lib/model` liegen Aufgabenlogik, Lernwelt, Auswahlregeln und Wissenskatalog. `lib/controller` koordiniert Profile, Sitzungen und Übungswege. `lib/view` zeigt Material und Berichte. `lib/infrastructure` bindet Dateien, Kryptografie und lokale Dienste an. Die versionierten Daten liegen unter `assets`. Nur der erneute Import benötigt den getrennten Prototyp. [Lokaler Start und Build](../README.md#lokal-entwickeln)

Der Bericht ist freiwillig. Ohne Freigabe sind Übungen möglich. Historische Vorschläge können nach einem Neustart erst wieder aus dem entschlüsselten Bericht abgeleitet werden. Die voreingestellten Schwellen und Abstände sind überprüfbare Annahmen. Die App schließt weder auf eine Diagnose noch auf die Ursache eines Fehlers. [Gerätefreigabe und Wiederherstellung](konzept-und-entscheidungen.md)

## Verbleibende Arbeit vor einer Freigabe

- **Lerninhalte**. Die Beispiele decken einen Teil des österreichischen Lehrplans ab. Eigenständige Aufgabensammlungen zur simultanen und quasi-simultanen Mengenerfassung, weitere fachübergreifende Wege, geprüfte österreichische Lautaufnahmen und eine breitere Sammlung an Sprachvarianten fehlen. Eine Stimme, die Wörter vorliest, ersetzt keine isolierte Lautübung.
- **Prüfung mit Menschen**. Übungswege, Lehrplanzuordnungen, Beobachtungsschwellen und die Verständlichkeit der Texte sind fachlich zu prüfen. Aus den automatisierten Tests lässt sich keine Wirkung bei Kindern ableiten. Es fehlen insbesondere Tests mit blinden, sehbehinderten, gehörlosen und schwerhörigen Menschen sowie echten Hilfsmitteln.
- **Recht und Schutz**. Vor dem Einsatz sind Zugriffsrechte bei geteilten Geräten, Löschung und Sicherungen, die Erforderlichkeit einer Datenschutz-Folgenabschätzung, Lizenzrechte, Store-Vorgaben und die Anwendbarkeit des Cyber Resilience Act fachkundig zu prüfen. Ein Rechtskataster und Module für weitere Länder sind Konzeptvorschläge. Keine externe Modellanbindung oder Zusage zur Datenlöschung durch fremde Anbieter. Ein lokal installierter Modellprozess muss gesondert geprüft werden.
- **Technik**. Aufgaben, Schwellen und Quellen sind zum Teil konfigurierbar. Texte liegen auch in deutschsprachigen Dart-Konstanten und einige Darstellungswerte direkt in Widgets. Eine zweite Sprache und vollständig austauschbare Gestaltung sind offen. Die statische Prüfung kontrolliert definierte Importgrenzen mit einzelnen Ausnahmen für bestehende Adapter sowie Android- und Apple-Deklarationen. Sie ersetzt keine unabhängige Sicherheitsprüfung oder Kontrolle des fertigen Binärprogramms.
- **Betrieb**. Der tägliche Prüfablauf ist im Repository vorbereitet. Sein Betrieb auf dem Server, ein unabhängiger Ausfallalarm, die vollständige Erfassung nativer Abhängigkeiten, produktive Signierschlüssel und die Freigabe aller Zielplattformen stehen aus. Die aktuelle Prüfung betrifft Linux auf AMD64.

## Tatsächlich ausgeführte technische Prüfungen

Geprüft mit Flutter 3.50.3 auf Linux AMD64 und erfundenen Profilen. Das lokale Debian-Paket trägt Version 0.4.0+7. Zum Testen auf einem kompatiblen Debian- oder Ubuntu-System das Paket über die Paketverwaltung öffnen. Alternativ aus dem Projektverzeichnis mit `flutter run -d linux` starten. Ein Bericht erfordert zusätzlich die lokale Gerätebestätigung.

| Prüfung | Ergebnis |
| --- | --- |
| Flutter-Gesamtlauf mit Abdeckung | 191 Tests bestanden. 4.870 von 6.030 erfassten Zeilen in 63 Dateien ausgeführt, rund 80,8 Prozent. Die Messung betrifft die im Bericht erfassten Dart-Dateien. |
| Format, Dateilänge, Importgrenzen und deklarierte Berechtigungen | Bestanden. Flutter-Analyse ohne Fehler oder Warnungen. 53 Hinweise, überwiegend zu veralteten Flutter-Schnittstellen. |
| Aufgabenimporte | Runden und Werkstätten erneut aus dem lokalen Prototyp und den Erweiterungen erzeugt. Beide Dateien stimmen bytegenau mit den ausgelieferten Daten überein. |
| Lehrplanprüfung | Vier Python-Tests bestanden. Beide RIS-Fassungen und die Prüfsummen der normalisierten Texte stimmten beim Abruf am 17. Dezember mit der technischen Erstaufnahme überein. Die fachliche Freigabe ist offen. |
| Abhängigkeiten | CycloneDX-Inventar für Dart und Flutter erzeugt. Der OSV-Lauf zur Sperrdatei meldete bei 70 Paketen keinen Treffer. Das ist eine Momentaufnahme. |
| Linux-Paket | Paket entpackt, alle drei Katalogdateien verglichen und das enthaltene Programm in einer isolierten grafischen Sitzung gestartet. Das Testprofil aus 0.3 behielt Wusel und die Geometrieauswahl. Lernwelt, Aufgabenwerkstatt und Lesehilfe für Rechengeschichten geöffnet. Keine systemweite Installation. |

Beim Ermitteln der Paketabhängigkeiten meldete das Debian-Werkzeug unter anderem Bibliotheksnamen ohne erkennbare Versionsnummer für Flutter und die JVM. Die Flutter-Bibliothek liegt im Paket. Das Testsystem hat Java installiert. Ein Installationstest auf einem frischen System ohne Java steht aus. Die Arbeitsstände der regulären Runden bleiben bei einem Abstecher ins gezielte Üben erhalten. Eine begonnene zusätzliche Themenrunde hat keinen eigenen dauerhaften Zwischenstand.
