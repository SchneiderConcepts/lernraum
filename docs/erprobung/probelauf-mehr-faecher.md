# Mehr Fächer · Probelauf für die Schulstufen 1 bis 4

**Empfehlung** – Für eine begleitete Durchsicht auf einem großen Bildschirm ist der Stand brauchbar. Vor einem selbstständigen Kinderpilot auf kleinen Geräten zuerst die Sichtbarkeit, die Fehlerhilfe und sechs Aufgaben überarbeiten. Für eine Bewertung der Fachkompetenz reichen diese Auswahlfragen allein nicht aus.

[Einzelprüfung aller 108 Aufgaben](einzelpruefung-mehr-faecher.md) · [Messwerte nach Profil und Bereich](messwerte-mehr-faecher.csv) · [Wiederholbarer Test](../../test/discovery_rehearsal_test.dart)

## Was wurde geprüft?

Der Probelauf umfasst die neun Bereiche unter **Mehr Fächer**. Je Schulstufe gibt es 27 Fragen mit Erklärung und je einem offenen Auftrag. Über alle Stufen sind das 24 Fragen im Sachunterricht, je 16 in Englisch und Deutsch, 12 in Mathematik sowie je acht in Verkehr, Musik, Kunst, Technik und Bewegung. Der bisherige Lehrplankatalog, die Werkstätten und Leserunden waren keine zusätzlichen Einzelprüfungen in diesem Lauf.

Geprüft wurde der Flutter-Arbeitsstand 0.9.4+17 im Projekt. Die zwölf Durchläufe starten über die echte Startseite im Schrittmodus mit einem frischen fiktiven Profil und manueller Vorleseeinstellung. Jedes Profil öffnet alle neun Bereiche in Reihenfolge, kontrolliert die Erklärung, öffnet sämtliche Praxisaufträge und gelangt nach dem letzten Auftrag zur ersten Frage zurück. Beim englischen Hörtext wird die Einblendung geprüft. Dateispeicherung und Pfad sind in vier eigenen Tests mit temporären Verzeichnissen aktiv. Die zwölf Layoutmessungen erfolgten ohne die zusätzliche Pfadleiste. Ein weiterer bestehender Test betrachtet die Navigation mit sichtbarem Pfad.

Jede Stufe hat drei fest vorgegebene Verhaltensweisen. Auf dem großen Bildschirm wird direkt richtig gewählt. Auf dem kleinen Bildschirm mit Standardschrift wird jede dritte Frage zunächst falsch beantwortet, beginnend bei Frage 1. Mit großer Schrift folgt auf jede falsche Wahl eine Korrektur. Das sind Prüffälle für die App. Sie sagen nichts über eine typische Fehlerquote von Kindern aus. Das Verhalten und die Bildschirmgröße variieren zusammen. Nur die Anzeige vor dem ersten Versuch lässt sich über alle Fragen unmittelbar vergleichen.

**Ergebnis der Hauptläufe** – 324 Fragen bearbeitet, 144 geplante erste Fehlversuche, 324 richtige Abschlüsse und 324 geöffnete Praxisaufträge. Die App akzeptierte die hinterlegten Lösungen. Die jeweils andere Option wurde bei allen 108 Fragen mindestens einmal abgelehnt. Die erste Fehlerrückmeldung und die Bestätigung nach Erfolg waren in allen geprüften Fällen erreichbar. Die App schrieb für diese freiwilligen Angebote keine Beobachtung in den angeschlossenen Testschreiber. Die zwölf zusätzlichen Doppelversuche sind in den 144 Fehlern nicht enthalten.

## Erreichbarkeit ohne Scrollen

Gemessen wurde, ob der Mittelpunkt des jeweiligen **Textes** im Flutter-Test direkt antippbar war. Ein angeschnittener Button kann noch teilweise sichtbar sein. Fehlt der Treffer, scrollt das Testprogramm erst nach der Messung zum Ziel und prüft erneut. Auf den Erfolg des automatisierten Tests allein darf man deshalb keine Freigabe stützen. Bei der englischen Höraufgabe wurde vor der Antwortmessung der Text eingeblendet.

| Display und Schrift | Beide Antworten erreichbar | Nur eine erreichbar | Keine erreichbar | Praxis direkt erreichbar | Weiter nach Praxis direkt erreichbar |
|---|---:|---:|---:|---:|---:|
| 1024 × 768 · 100 % | 108 | 0 | 0 | 108 | 108 |
| 320 × 568 · 100 % | 73 | 29 | 6 | 107 | 46 |
| 320 × 568 · 150 % | 0 | 2 | 106 | 7 | 0 |

Ein Kind, das nur den ersten sichtbaren Vorschlag erkennt, kann schon dadurch zu einer bestimmten Wahl gelenkt werden. Bei 150 % Schrift lag nach jedem der 108 ersten Fehler auch die richtige Antwort außerhalb der direkt erreichbaren Fläche. Die Oberfläche verlangt hier wiederholtes Suchen und Scrollen.

### Zwölf Einzelprotokolle

Jede Zeile bezieht sich auf 27 Aufgaben. **Fehler** zählt geplante erste Fehlversuche. **Mind. eine**, **Beide**, **Praxis** und **Weiter** zählen Fälle außerhalb der direkt erreichbaren Fläche. **Korrektur** zählt die nach einem Fehler außerhalb liegenden richtigen Antworten. Bei null Fehlversuchen entfällt diese Prüfung. Die letzte Spalte zeigt pro Profil eine gesonderte Stichprobe nach zweimal derselben falschen Wahl im letzten Sachunterrichtsthema.

| Profil | Stufe | Größe · Schrift | Fehler | Mind. eine | Beide | Praxis | Weiter | Korrektur | Zweiter Hinweis sichtbar? |
|---|---:|---|---:|---:|---:|---:|---:|---:|---|
| Wolke | 1 | 1024 × 768 · 100 % | 0 | 0 | 0 | 0 | 0 | 0 | ja |
| Moos | 1 | 320 × 568 · 100 % | 9 | 6 | 1 | 0 | 11 | 6 | ja |
| Stern | 1 | 320 × 568 · 150 % | 27 | 27 | 27 | 24 | 27 | 27 | nein |
| Farn | 2 | 1024 × 768 · 100 % | 0 | 0 | 0 | 0 | 0 | 0 | ja |
| Nebel | 2 | 320 × 568 · 100 % | 9 | 1 | 0 | 0 | 12 | 4 | ja |
| See | 2 | 320 × 568 · 150 % | 27 | 27 | 26 | 26 | 27 | 27 | nein |
| Mond | 3 | 1024 × 768 · 100 % | 0 | 0 | 0 | 0 | 0 | 0 | ja |
| Wiese | 3 | 320 × 568 · 100 % | 9 | 13 | 2 | 0 | 14 | 5 | nein |
| Klee | 3 | 320 × 568 · 150 % | 27 | 27 | 26 | 24 | 27 | 27 | nein |
| Sand | 4 | 1024 × 768 · 100 % | 0 | 0 | 0 | 0 | 0 | 0 | ja |
| Wind | 4 | 320 × 568 · 100 % | 9 | 15 | 3 | 1 | 25 | 6 | nein |
| Tau | 4 | 320 × 568 · 150 % | 27 | 27 | 27 | 27 | 27 | 27 | nein |

## Fachliche und pädagogische Bewertung

| Stufe | Als begleitete Übung passend | Präzisieren | Vor Erprobung ändern | Beobachtung für den nächsten Durchgang |
|---|---:|---:|---:|---|
| 1 | 16 | 10 | 1 | Zeigen oder legen lassen, bevor mehrere Sätze gelesen werden müssen. |
| 2 | 17 | 9 | 1 | Eine Handlung auf eine neue Vorlage übertragen lassen, etwa Messen ab einer anderen Startzahl. |
| 3 | 18 | 7 | 2 | Nur eine Bedingung im Versuch verändern und den Vergleich begründen lassen. |
| 4 | 17 | 8 | 2 | Voraussetzungen für einen Schluss benennen und ein Gegenbeispiel ausprobieren lassen. |
| **Gesamt** | **68** | **34** | **6** | |

Die Rechenwege und Zahlen der zwölf Mathefragen sind unter den jeweils naheliegenden Bedingungen schlüssig. Bei den englischen Aufgaben passen die vorgesehenen Bedeutungen. In der Prüfung der einzelnen Fächer wurden die Fragen mit ihren Optionen und Erklärungen gelesen und die geforderte praktische Leistung dem Lernziel gegenübergestellt. Die Einstufungen sind redaktionelle Urteile einer ersten Durchsicht. Der technische Test nutzt den Lösungsschlüssel der App und kann ihn fachlich nicht unabhängig bestätigen.

### Sechs vorrangige Änderungen

| Stufe und Thema | Konkreter Befund | Vorschlag für die Nachprüfung |
|---|---|---|
| 1 · Länge vergleichen | Ein gemeinsamer Start an einer Linie genügt bei schräg liegenden Stiften nicht. | Zwei Stifte parallel und rechtwinklig zur Startlinie anlegen. Erst dann die Spitzen vergleichen. |
| 2 · Abdruck | Der Titel nennt wörtlich die gesuchte Antwort. Auch der erste Test fand zwei gleichlautende Texte. | Neutraler Titel „Farbe auf Papier“. Das Kind beschreibt, wie der Abdruck entstand. |
| 3 · Wetter beobachten | Offen bleibt, ob sich die Frage auf verschiedene Tage oder auf die Erwärmung innerhalb eines Tages bezieht. | „Wie findest du heraus, ob es an drei Tagen jeweils um zwölf Uhr wärmer wird?“ Gleicher Ort, gleiche Zeit, drei Messwerte. |
| 3 · Die Legende | Das Zeichen markiert einen Brunnen. Über tatsächlich vorhandenes Wasser sagt es nichts aus. | „Welches Zeichen steht auf diesem Plan für einen Brunnen?“ Einen echten kleinen Plan dazustellen. |
| 4 · Wie ein Roboter | Bei einer Drehung nach rechts fehlt der Winkel. | Eine Vierteldrehung im Uhrzeigersinn vorgeben. Aus Norden folgt Osten. |
| 4 · Regeln anpassen | Abwechseln garantiert bei einer ungeraden Zahl von Versuchen keine gleichen Anzahlen. | Zwei Teams erhalten insgesamt acht Versuche. Den Unterschied zu sieben Versuchen erklären lassen. |

### Welche Erwartungen trägt der Probelauf?

**Eine Sache nach der anderen.** Frage, Begründung und Praxis sind getrennte Ansichten. Die Zahl der sichtbaren Schritte ist dennoch hoch. Bei 70 von 108 Praxistexten kommen mindestens zwei Punkte vor. Das ist nur eine formale Auffälligkeit. Besonders bei „Entwurf testen“ folgen Skizzieren, Bauen und Vergleichen unmittelbar aufeinander. Sinnvoll wären einzeln sichtbare Schritte mit einer Materialangabe vor Beginn.

**Fehler als Lerngelegenheit.** Die App bedankt sich für eine richtige Wahl mit einer konkreten Begründung. Nach einem Fehler steht nur eine allgemeine Aufforderung zum erneuten Versuch. Bei genau zwei Optionen genügt danach ein Wechsel. Im Doppelversuch erschien der Hinweis beim ersten Mal in 12 von 12 Fällen im Blickfeld, beim zweiten Mal in 6 von 12. Auf dem kleinen Bildschirm mit 150 % waren es beim zweiten Mal 0 von 4. In der Ansicht bleibt der Schlüssel bei erneutem Fehler gleich. Die bereits zum Antwortfeld gescrollte Seite springt dadurch nicht wieder zum Hinweis. Ein kurzer Hinweis direkt an der Auswahl sollte den nächsten Denkweg zeigen.

**Pfad und Wiedereinstieg.** In allen vier Speichertests brachten zwei Fehler keinen Schritt. Eine anschließende richtige Wahl brachte einen Schritt. Erneutes Prüfen derselben bereits gelösten Ansicht brachte keinen weiteren. Manuelles Wiederöffnen und erneutes Lösen derselben Frage brachte dagegen einen zweiten Schritt. Der Pfad stoppt bei 15, obwohl der Rundgang 27 Fragen umfasst. Nach Schließen und Neuladen während des ersten Praxisauftrags öffnete sich in allen Stufen Frage 2. Die Praxisphase bleibt nicht erhalten. Außerdem führt eine nur manuell ausgewählte, ungelöste Aufgabe nach Verlassen des Fachs zum vorherigen gespeicherten Stand zurück. Profil und Schulstufe blieben getrennt. Der Pfad eignet sich als Ermutigung, seine Schrittzahl ist kein Nachweis unterschiedlicher beherrschter Aufgaben.

**Fachleistung.** Ein Kind kann die deutsche Bedeutung von „sun“ wählen, ohne das Wort schreiben zu können. Auch der Klick auf „Viermal“ zeigt noch kein Takthalten. Die App trennt die freiwillige Praxis vom Bericht. Diese Trennung sollte bleiben. Für die spätere Beobachtung unterscheiden, ob ein Kind eine Antwort gewählt, begründet oder an einem neuen Beispiel praktisch gezeigt hat. Beim Englischhören das Mitlesen gesondert kennzeichnen. Bei praktischen Verkehrsaufgaben bleibt die Begleitung außerhalb der App notwendig.

## Entscheidung und Kriterien für eine Nachprüfung

1. **Bedienung zuerst.** Auf 320 × 568 bei 100 und 150 % muss die nächste Handlung erkennbar sein. Bei längeren Fragen einen eigenen Antwortschritt anbieten. Beide Optionen in diesem Schritt und die Weiter-Taste nach der Praxis ohne Suchscrollen erreichbar machen. Die gewählte Schriftgröße erhalten.
2. **Fehlerhilfe und Sachkorrektur.** Für alle 108 Fragen beim zweiten Fehler eine sichtbare, fachbezogene Hilfe prüfen. Die sechs genannten Aufgaben mit einer zweiten Fachperson gegenlesen. Bei den 34 weiteren Aufgaben die Hinweise aus der Einzelprüfung einzeln abarbeiten.
3. **Wiedereinstieg und Pfad.** Während einer offenen Praxisarbeit nach Neustart wahlweise zurück zum Auftrag oder ausdrücklich überspringen. Wiederholungen und erstmalige Abschlüsse unterscheidbar machen. Keine praktischen Leistungen automatisch bescheinigen.
4. **Begleitete Erprobung.** Zuerst pro Stufe eine neue Aufgabe aus zwei verschiedenen Fächern mit Erwachsenen durchspielen. Danach mit der [Erprobungsmappe](README.md) prüfen, ob eine Erprobung mit Kindern verantwortbar ist. Als Beobachtung festhalten, ob das Kind den nächsten Schritt findet, einen Fehler erklären kann und eine ähnliche Aufgabe ohne Antwortvorgaben bewältigt. Abbruch oder Pause jederzeit ermöglichen.

## Quellen, Grenzen und Wiederholung

Grundlage sind der [österreichische Volksschullehrplan, Anlage 1](https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Anlage=1&Gesetzesnummer=10009275), die Projektmatrizen für [Kernfächer](../lehrplan-kernfaecher.md), [Sachunterricht und Mobilität](../lehrplan-sachunterricht.md) und [weitere Fächer](../lehrplan-weitere-faecher.md). Für die Verkehrssituationen wurden die AUVA-Hinweise zum [Schulweg](https://auva.at/blog/schulwegtraining-schritte) und zu [Sichtbereichen](https://auva.at/blog/alles-im-blick) herangezogen.

Der Test misst weder Lernzuwachs noch Aufmerksamkeit, Frustration, selbstständiges Finden, Aussprache, Klangqualität oder tatsächliche Ausführung. Es wurden keine Kinder getestet. Die App wurde über Flutter-Widgettests im Projekt bedient. Es gab keinen Gerätetest der installierten Datei. Der Probelauf simuliert keine gesamte Schulstunde. Einen separaten technischen Nachweis für Pausen und Tagesziele liefern die bestehenden Tests.

Mit der projektgebundenen Flutter-Version im Ordner lernraum ausführen.

```sh
flutter test --no-pub -r expanded test/discovery_rehearsal_test.dart test/discovery_test.dart
flutter test --no-pub -r expanded
```

Der vollständige Lauf bestand 435 Tests, davon 16 neue Prüffälle. Die Protokollzeilen METRIC enthalten nach Profil, Stufe und Bereich die sieben Messwerte nach der Fragenzahl in der Reihenfolge der CSV-Datei. RESULT nennt Einstieg, Abschlüsse, Erstfehler und Praxisaufrufe. RETRY nennt die Sichtbarkeit beim ersten und zweiten Fehler der Zusatzprobe. Die Antwortpositionen werden gemischt. Einzelne Messwerte können daher bei Wiederholung abweichen. Ein bestandener Test bestätigt die Erreichbarkeit nach gegebenenfalls automatischem Scrollen. Die Werte vor dem Scrollen werden zur Bewertung separat ausgewiesen.

Prüfsummen des untersuchten Stands (SHA-256)

- discovery_tasks.dart `fe10fa5c8f4c4f6fa1b61ad9a8b54089d940a044f6eda8b5da68841a3e9eae2b`
- creative_tasks.dart `aa5ce6c222a15f00e1834557a2c64b371f8eae0e41a1b3c41441e4530a3185cc`
- discovery_controller.dart `c4d64e26ac93d84df520fb4be6fe8efbe855fc13623b0e3a94f590ec027eab4b`
- discovery_page.dart `96ca3bf077d3b9d36a7faa367bebd7a4e6766b8ec414596adee8ea45b82e217a`
