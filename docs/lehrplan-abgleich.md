# Lernraum und der österreichische Volksschullehrplan 1–4

**Nachtrag zum Entwicklungsstand** · Die folgende Bestandsaufnahme beschreibt den Ausgangspunkt. [Mehr Fächer](mehr-faecher.md) dokumentiert die anschließenden Ergänzungen und ihre Grenzen. Das Leseangebot umfasst jetzt 72 Texte.

27. Dezember 2026 · Schuljahr 2026/27 · Lokaler Entwicklungsstand der installierbaren Flutter-App einschließlich noch nicht eingecheckter Änderungen. Keine Aussage über einen veröffentlichten Build oder den Browser-Prototyp.

**Für alle 40 Mathematik- und 40 Deutschziele gibt es Aufgaben.** In beiden Fächern sind alle vier Kompetenzbereiche auf jeder Stufe vertreten. Wo ein Kind frei spricht, schreibt, zeichnet, misst oder experimentiert, bleibt die Qualität der Ausführung vielfach offen. Für die übrigen Fächer gibt es einzelne Anknüpfungspunkte, aber keinen durchgängigen Fachlehrgang. Der [bisherige Produktauftrag](../README.md) konzentriert sich auf Mathematik und Deutsch.

## Wo die Details stehen

- [80 Einzelziele und 37 Deutsch-Anwendungsbereiche](lehrplan-einzelziele.md) mit Aufgabenzahlen, Beispielen, Zuordnungen und jeweils einer zusätzlichen Beobachtungsfrage.
- [Deutsch und Mathematik](lehrplan-kernfaecher.md) mit Lücken nach Stufe und Kompetenzbereich.
- [Sachunterricht und Verkehrsbildung](lehrplan-sachunterricht.md) mit 24 bzw. 8 Feldern und möglichen Anknüpfungen.
- [Fremdsprache, Musik, Kunst, Technik und Sport](lehrplan-weitere-faecher.md) mit den stufenspezifischen Anforderungen je Kompetenzbereich.

## Umfang des Regelunterrichts

Die Zahlen zählen die Aufzählungspunkte der Kompetenzbeschreibungen im neunten Teil der [RIS-Anlage A](https://ris.bka.gv.at/eli/bgbl/1963/134/ANL1/NOR40271469), jeweils bis zum Abschnitt der Anwendungsbereiche. Ein Punkt kann mehrere Handlungen enthalten. Gleichartige Anforderungen kehren auf höheren Stufen wieder. Die Zahlen sind eine Orientierung für die Materialplanung. Sie lassen sich weder in eine Prozentzahl der Lehrplanerfüllung noch in Unterrichtszeit umrechnen.

| Fach oder Übung | 1 | 2 | 3 | 4 | Abgleich mit der App |
|---|---:|---:|---:|---:|---|
| Deutsch | 10 | 10 | 10 | 10 | Alle 40 mit eigenem Ziel und Aufgaben. Zusätzlich 8/10/9/10 Anwendungsbereiche verknüpft. |
| Mathematik | 10 | 10 | 10 | 10 | Alle 40 mit eigenem Ziel und Aufgaben. Lösungswege und praktische Ausführung nur teilweise sichtbar. |
| Sachunterricht | 12 | 12 | 12 | 12 | Überschneidungen bei Klassenrat, Zeit, Raum und Geld. Eigene Untersuchungen, Dokumentation und fachliche Auswertung fehlen als Reihe. |
| Lebende Fremdsprache | 5 | 7 | 9 | 9 | Kein Sprachlehrgang. Stufen 1–2 integrativ je 32 Jahresstunden, 3–4 Pflichtfach. |
| Musik | 10 | 10 | 10 | 10 | Klatschimpulse, keine musikalische Progression. |
| Kunst und Gestaltung | 9 | 9 | 10 | 10 | Zeichnen als Ausdruckshilfe, keine systematische Bildpraxis und Reflexion. |
| Technik und Design | 9 | 9 | 7 | 7 | Falt- und Bauaufträge in Mathematik, kein eigener Werkprozess. |
| Bewegung und Sport | 10 | 10 | 10 | 10 | Bewegungspausen, kein stufenbezogenes Sportprogramm. |
| Verkehrs- und Mobilitätsbildung | 4 | 4 | 3 | 3 | Schulwegdaten, keine systematische Gefahrenbeurteilung oder Verkehrspraxis. Integrativ je zehn Jahresstunden. |
| Religion | separat | separat | separat | separat | Kein konfessioneller Lernweg. Eigene Lehrpläne siehe unten. |

## Welche Aufgaben Kinder erreichen

Über ein ausgewähltes Profil im entsperrten Erwachsenenbereich **Im Lehrplan stöbern** öffnen, Fach und Schulstufe wählen, dann Bereich und Ziel. [App-Start](../lib/main.dart), [Erwachsenenbereich](../lib/view/guardian_page.dart) und [Zielauswahl](../lib/view/curriculum_page.dart) verbinden die Daten mit der Oberfläche. Die fachbezogenen Runden und Werkstätten sind zusätzliche Einstiege.

| Stufe | Mathe automatisch | Mathe offen | Deutsch automatisch | Deutsch offen | Summe |
|---|---:|---:|---:|---:|---:|
| 1 | 36 | 8 | 31 | 19 | 94 |
| 2 | 38 | 10 | 34 | 16 | 98 |
| 3 | 44 | 8 | 32 | 18 | 102 |
| 4 | 48 | 8 | 33 | 17 | 106 |
| Gesamt | 166 | 34 | 130 | 70 | 400 |

- Die [Grundaufgaben](../assets/curriculum/) umfassen 240 Einträge. Die [Ergänzungen](../assets/practice/) liefern je Ziel zwei weitere. Laut [Aufgabenmodell](../lib/model/curriculum.dart) sind Auswahl, Reihenfolge und Zahl automatisch prüfbar. Die 104 offenen Aufgaben umfassen 75 Arbeitsaufträge und 29 Schreibaufgaben. Eine ausgefüllte Checkliste bestätigt keine fachliche Richtigkeit.
- Die [Lernwege](../assets/paths/) enthalten 128 Mathematik- und 100 Deutschrouten. [Runden](../assets/rounds.json) enthalten zusätzlich 120 Mathe-, 32 weitere Matheübungs- und 48 Leseeinträge. [Werkstätten](../assets/workshops.json) enthalten 56 Zahlen- und 105 Spracheinträge. Diese Bestände werden getrennt geführt, weil sie sich inhaltlich überschneiden und nicht durchgehend einzelnen Lehrplanzielen zugeordnet sind.
- **Beispiel M4.04** – Die schriftlichen Grundrechenarten einschließlich Division durch 24 kommen tatsächlich vor. Eine richtige Endzahl lässt offen, ob das Kind die Teilprodukte und Überträge korrekt notiert hat. **Beispiel D4.05** – Kinder schreiben einen eigenen Infotext und ordnen Schritte der Quellenarbeit. Ob der Text die Angaben beider Quellen richtig wiedergibt, muss jemand lesen und beurteilen.

## Was pro Stufe zuerst vertieft werden sollte

| Stufe | Deutsch | Mathematik | Geeignete gemeinsame Anwendung |
|---|---|---|---|
| 1 | Fremde Wörter selbst erlesen, Buchstaben bilden, mündlich nacherzählen | Zahlen bis 100 strukturiert darstellen, reale Größen messen | Schulwege zählen, Strichliste erstellen, unterwegs Orientierungspunkte zeigen |
| 2 | Lesefluss am unbekannten Text, eigene Mitteilung überarbeiten | Zahlen bis 1000 darstellen, Diagramme selbst erstellen, Lineal anlegen | Pflanzen beobachten, Wachstum messen, kurze Dokumentation schreiben |
| 3 | Sachtext erschließen, Anleitung erproben, Rechtschreibstrategie erklären | Schriftliche Zwischenschritte, Überschlag und Konstruktion prüfen | Wetterdaten sammeln, vergleichen und Ergebnisse erklären |
| 4 | Quellen abgleichen, Medienwirkung beurteilen, Diskussion leiten | Brüche darstellen, Zufallsversuch protokollieren, Flächen und Maßstab begründen | Schulhof vermessen, Plan erstellen, über Nutzung und Naturschutz beraten |

## Alle 13 übergreifenden Themen

Die Zielperspektive in Teil 4 reicht bis zum Ende der Grundschule. Einzelbeispiele sind als Anknüpfung ausgewiesen. Wo kein systematischer Aufbau erkennbar ist, steht eine konkrete Ergänzung.

| Thema | Befund | Noch zu erarbeiten |
|---|---|---|
| Bildungs-, Berufs- und Lebensorientierung | Interessenwahl und Reflexion eigener Arbeit | Stärken mit Tätigkeiten, Berufen und Bildungswegen verbinden |
| Entrepreneurship Education | Planen und gemeinsames Entscheiden im Klassenrat | Eigene Idee planen, Ressourcen einsetzen, Ergebnis auswerten |
| Gesundheitsförderung | Pausen, Bewegungsangebote, individuelle Lernzeit | Wohlbefinden, Ernährung, Prävention und Hilfesuche als Lernziele |
| Informatische Bildung | Reihenfolgen und digitale Bedienung | Abläufe selbst entwerfen, Fehler finden, Daten und digitale Systeme erklären |
| Interkulturelle Bildung | Türkische Sprachhilfen und Perspektivwechsel | Mehrsprachige Erfahrungen und Vorurteile gemeinsam reflektieren |
| Medienbildung | D2.04 und D4.04 vergleichen Medien, Erzählung und Werbung | Informationen selbst prüfen, Medien gestalten, Privatsphäre begründen |
| Politische Bildung | D3.01 und D4.01 enthalten Klassenrat und Beschlüsse | Kinderrechte, Institutionen und Wirkung gemeinsamer Entscheidungen |
| Reflexive Geschlechterpädagogik und Gleichstellung | Kein systematischer Lernweg belegt | Rollenbilder, faire Aufgabenverteilung und gleiche Chancen untersuchen |
| Sexualpädagogik | Kein systematischer Lernweg belegt | Altersgemäße Körperbildung, Gefühle, Grenzen und Vertrauenspersonen |
| Sprachliche Bildung und Lesen | Deutsch, Leseaufgaben, sprachliche Hilfen in Mathematik | Fachsprache weiterer Fächer aktiv anwenden und Transfer beobachten |
| Umweltbildung für nachhaltige Entwicklung | D4.01 wägt Tierschutz und sichere Wege ab | Folgen beobachten, eigene Maßnahmen durchführen und beurteilen |
| Verkehrs- und Mobilitätsbildung | M1.02 vergleicht Wege anhand von Strichen | Gefahren erkennen, Verkehrsmittel abwägen und begleitet üben |
| Wirtschafts-, Finanz- und Verbraucherbildung | M1.07, M2.06, M4.05 und D4.04 verbinden Geld, Preise und Werbung | Budget, Bedürfnisse, Kaufentscheidungen und Produktionsbedingungen |

## Angebote mit eigenen Voraussetzungen

- **Religion** – Teil 7 verweist auf zwölf gesonderte Lehrpläne für katholischen, evangelischen, altkatholischen, islamischen, israelitischen, neuapostolischen, orientalisch-orthodoxen, griechisch-orientalischen, buddhistischen, alevitischen und freikirchlichen Unterricht sowie die Kirche Jesu Christi der Heiligen der Letzten Tage. Für keinen ist ein eigener Fachkatalog vorhanden. Die konfessionellen Einzelziele wurden nicht gesondert geprüft.
- **Deutsch als Zweitsprache** – Die Zusätze für ordentliche Schülerinnen und Schüler und für außerordentliche im Deutschförderkurs unterscheiden sich vom regulären Deutschlehrplan. Die App unterstützt Vorlesen, Lautarbeit und türkische Tipps. Es fehlt ein eigener Aufbau nach Sprachstand für Hörverstehen, Sprechen, Lesen, Schreiben, Wortschatz, Strukturen und Aussprache.
- **Deutschförderklasse und Orientierungsklasse** – Teil 10 umfasst auch Sprachlernstrategien, soziale und interkulturelle Kompetenzen. Zur Orientierung kommen Vorläuferfertigkeiten, Schulalltag, Werte und Zusammenleben hinzu. Sprachwerkstatt und Gesprächsaufträge decken Ausschnitte ab. Alphabetisierung in einer weiteren Schrift, Einstufung und ein vollständiger Förderverlauf sind nicht ausgewiesen.
- **Bilinguale Klassen mit Englisch als Unterrichtssprache** – Eigener Englischplan mit mündlicher Sprache, Lesen, Textverfassen, Rechtschreibung und Sprachbetrachtung. Kein entsprechender englischer Lernweg. Die gestaffelte Einführung ist zu beachten.
- **Unverbindliche Übungen** – Keine eigenständigen Reihen für Chorgesang, Spielmusik, Bewegung und Sport, darstellendes Spiel, musikalisches und bildnerisches Gestalten, zusätzliche lebende Fremdsprache, Österreichische Gebärdensprache, Interessen- und Begabungsförderung oder Erstsprachenunterricht. Rollenspiele, Themenwahl und türkische Bedienung bieten einzelne Zugänge. Das konkrete Angebot hängt von der Schule ab.
- **Förderunterricht und allgemeine Didaktik** – Profile, individuelle Wege, Hilfen, kurze Einheiten, Pausen, Barrierefreiheitsoptionen, Rückmeldungen und Berichte unterstützen Differenzierung, digitale Arbeit, Lernbegleitung und sprachsensiblen Unterricht. Inklusive Zusammenarbeit, Unterrichtsplanung, respektvolles Gruppenklima, individuelle Förderkonzepte und transparente Leistungsbeurteilung bleiben Aufgaben der Beteiligten in der Schule. Sie sind keine automatisch fehlenden App-Funktionen.

## Empfehlung für die nächste Version

1. **Bestehende 104 offene Aufgaben zuerst verbessern.** Je Aufgabe eine beobachtbare Leistung, ein Beispiel für eine gelungene Lösung und einen typischen Stolperstein ergänzen. Selbstkontrolle, Beobachtung durch eine Begleitperson und automatische Prüfung im Bericht getrennt halten.
2. **Transfer überprüfen.** Pro Ziel eine neue Situation ohne vorgegebene Lösungsstrategie erproben. Bei Lesen die Nutzung der Vorlesehilfe berücksichtigen. Bei Mathematik auch Rechenweg, Zeichnung oder Materialhandlung besprechen. Mit den [Erprobungsunterlagen](erprobung/README.md) dokumentieren.
3. **Bei Erweiterung über die Kernfächer hinaus mit Sachunterricht beginnen.** Pro Stufe einen gemeinsamen Auftrag aus der Tabelle oben erproben. Erst als Fachabdeckung zählen, wenn das Kind die Sachfrage bearbeitet und eine passende Rückmeldung erhält. Verkehrspraxis und körperliche Fertigkeiten vor Ort begleiten.

## Quellen, Übergangsstand und Kontrolle

- [Anlage A im RIS](https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Anlage=1&Gesetzesnummer=10009275), Teile 1–7, 9 und 10. Der Vergleich gilt für die österreichische Regelvolksschule. Vorschule, besondere Schularten, eigene Minderheitenschulpläne, individuelle sonderpädagogische Lehrpläne und standortspezifische Ergänzungen sind außerhalb des Abgleichs.
- [Artikel I § 5, insbesondere Absätze 28 und 31–33](https://ris.bka.gv.at/eli/bgbl/1963/134/A1P5/NOR40271468). Die Grundreform erreicht seit September 2026 Stufe 4. Die Novelle 204/2024 erreicht 2026/27 Stufen 1–3, die Änderungen nach Abs. 32 Z 1 Stufen 1–2. Für Deutschförderklassen gilt Abs. 33. Die Übersicht verwendet die konsolidierte Anlage als Planungsgrundlage. Sie rekonstruiert nicht jede ältere Teilfassung je Jahrgang. Den älteren Vergleich der Kernfächer dokumentiert [die Zielübersicht](lehrplan-ziele.md).
- Am 27.12.2026 bestätigte `python3 tool/check_curriculum.py` beide gespeicherten RIS-Fassungen als unverändert. `python3 tool/check_learning_release.py` bestätigte 80 Ziele sowie 296 geschlossene und 104 offene Aufgaben. Die unabhängige fachliche Prüfung ist ausständig.
- `flutter test --no-pub test/curriculum*test.dart test/practice_routing_test.dart` bestand mit 24 Tests. Datenprüfung und ausgewählte Oberflächentests belegen die im Projekt vorhandenen Zugänge. Es gab keinen manuellen Durchlauf aller Aufgaben auf allen Plattformen und keine Prüfung der Lernwirkung mit Kindern.
