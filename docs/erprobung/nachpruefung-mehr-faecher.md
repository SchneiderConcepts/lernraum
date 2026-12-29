# Mehr Fächer · Nachprüfung aller vier Schulstufen

Alle zwölf fiktiven Profile erreichten 36 von 36 Schritten. Der größte Unterschied zum [ersten Probelauf](probelauf-mehr-faecher.md) zeigt sich auf dem kleinen Bildschirm mit großer Schrift. Bei allen 108 bisherigen Fragen waren beide Antworttexte ohne Scrollen erreichbar. Zuvor gelang das bei keiner Frage.

[Messwerte vorher](messwerte-mehr-faecher.csv) · [Messwerte nachher](messwerte-mehr-faecher-nachpruefung.csv) · [40 Überarbeitungen und 36 zusätzliche Aufgaben](aenderungen-mehr-faecher.md) · [Testablauf](../../test/discovery_rehearsal_test.dart)

## Was sich für Kinder ändert

1. Die sechs fachlichen Korrekturen betreffen die Lage der Stifte, den verräterischen Titel beim Abdruck, die Messzeiten, die sichtbare Legende, den Drehwinkel und die Anzahl der Spielversuche.
2. Bei 34 weiteren Aufgaben sind Fragestellung, Auswahl, Erklärung oder Praxis genauer auf das Lernziel abgestimmt. Beim Abschreiben folgt etwa ein eigener Satz mit einer anderen Obstsorte.
3. Antworttasten und nächste Handlung haben einen eigenen Bereich. Längere Texte lassen sich unabhängig davon verschieben. Auf schmalen Geräten hat „Übung wechseln“ in der Kopfleiste Vorrang vor dem Fachnamen.
4. Alle 144 Aufgaben haben zwei inhaltliche Hilfen. Nach einem Fehler folgt ein Denkanstoß, nach dem zweiten ein konkreterer Vorschlag. Die Erklärung erscheint nach der richtigen Lösung.
5. Die 144 Praxisaufträge bestehen aus 448 einzeln angezeigten Schritten. Kinder können zurückgehen, den Auftrag fortsetzen oder ihn ausdrücklich überspringen.
6. Der Fächerpfad zeigt je Stufe 36 verschiedene Lösungen. Er lässt sich zur Fachübersicht öffnen. Wiederholen und Praxis bringen keine weiteren Schritte. Das Weltbild behält seine Grenze von 15. Im ruhigen Modus bleibt die Leiste verborgen.
7. Am Ende jedes Fachs folgt eine neue Anwendung. Insgesamt gibt es 17 Reihenfolgen, zehn Aufgaben mit zwei richtigen Optionen und neun Zahleneingaben. In Englisch lässt sich der Hörtext bei den neuen Aufgaben auf Wunsch anzeigen.
8. Der wiederholbare Probelauf prüft alle vier Stufen einschließlich wiederholter Fehler, Fachwechsel, Rückkehr zur ersten Aufgabe und Wiederaufnahme nach einem Neustart.

## Vergleich der bisherigen 108 Fragen

Jede Zelle zeigt die Zahl der direkt erreichbaren Fälle vor und nach dem Umbau. Je Bildschirmkonfiguration wurden 108 Fragen geprüft. Bei Korrekturen zählt nur die Teilmenge mit geplantem Erstfehler.

| Bildschirm und Schrift | Beide Antworten | Praxis öffnen | Weiter nach Praxis | Korrektur nach erstem Fehler |
|---|---:|---:|---:|---:|
| 1024 × 768 · 100 % | 108 → 108 | 108 → 108 | 108 → 108 | keine Erstfehler |
| 320 × 568 · 100 % | 73 → 108 | 107 → 108 | 46 → 108 | 15 → 36 von 36 |
| 320 × 568 · 150 % | 0 → 108 | 7 → 108 | 0 → 108 | 0 → 108 von 108 |

Die Zusatzprobe mit zweimal derselben falschen Wahl im letzten bisherigen Sachunterrichtsthema zeigte die zweite Rückmeldung zuvor bei sechs und nun bei allen zwölf Profilen. Bei 150 % Schrift wurde diesmal außerdem nach der ersten Messung jede der 108 bisherigen Fragen nochmals falsch beantwortet. Die zweite Hilfe und die richtige Option waren in allen 108 Fällen direkt erreichbar.

## Profile und Umfang

| Stufe | Groß · direkt richtig | Klein · jede dritte zunächst falsch | Klein · 150 % · jede zunächst falsch | Abschlüsse | Angezeigte Praxisschritte |
|---|---|---|---|---:|---:|
| 1 | Wolke | Moos | Stern | 108 | 309 |
| 2 | Farn | Nebel | See | 108 | 339 |
| 3 | Mond | Wiese | Klee | 108 | 342 |
| 4 | Sand | Wind | Tau | 108 | 354 |
| Gesamt | 4 | 4 | 4 | 432 | 1.344 |

Die Verhaltensvorgaben in den Spalten beziehen sich auf die bisherigen Fragen. Dazu gehören 324 Abschlüsse und 144 geplante Erstfehler. Bei allen 108 Durchgängen der neuen Aufgaben wurden zwei Fehler und anschließend eine richtige Lösung vorgegeben. Alle 432 Praxisaufträge wurden geöffnet und schrittweise durchlaufen. Der angeschlossene Testschreiber erhielt keine Lernbeobachtungen.

Vier separate Dateitests starten nach dem zweiten Praxisschritt neu, prüfen die Rückkehr zu diesem Schritt, überspringen den Auftrag und testen Wiederholungen, doppelte Eingaben sowie getrennte Profile und Schulstufen. Die [Katalogtests](../../test/discovery_test.dart) prüfen zusätzlich die sechs Korrekturen und rechnen die neun Zahlenlösungen unabhängig nach. Die übrigen automatisierten Lösungsvergleiche verwenden den App-Schlüssel.

## Aussagekraft und nächste Erprobung

Gemessen wurde im Flutter-Widgettest der direkt antippbare Mittelpunkt des Textes oder der Schaltfläche. Das belegt weder vollständige Sichtbarkeit langer Texte noch selbstständiges Finden durch ein Kind. Die Pfadleiste war diesmal sichtbar. Das Menü und die englische Textanzeige dürfen beim Aufruf scrollen. Die ursprüngliche CSV bleibt unverändert. Die neue CSV zählt je Bereich die bisherigen Fragen. Fehlende Erfolgs-, Praxis- und Weitertexte würden auch bei den Zusatzaufgaben den Test abbrechen.

Für eine begleitete Durchsicht zuerst je Stufe zwei neue Aufgaben mit einer erwachsenen Person ausprobieren. Die sechs Fachkorrekturen unabhängig gegenlesen lassen. In der [Erprobungsmappe](README.md) getrennt festhalten, ob das Kind den nächsten Schritt findet, einen Fehler in eigenen Worten erklären kann und eine ähnliche Aufgabe ohne Vorgaben löst. Bei Bedarf jederzeit pausieren oder abbrechen.

| Stufe | Erste Aufgabe und freie Anschlussfrage | Zweite Aufgabe und freie Anschlussfrage |
|---|---|---|
| 1 | Pflanzenfolge ordnen. Was wächst aus einer Bohne? | Bis zehn ergänzen. Wie viele fehlen bei sechs? |
| 2 | Band von 4 bis 12 cm messen. Wie lang ist der Abschnitt von 3 bis 9? | Schwammdruck ordnen. Wie erklärst du das Drucken einem anderen Kind? |
| 3 | Papierbrücken vergleichen. Was darf sich zwischen zwei Versuchen ändern? | Eine Bildfolge legen. Was malst du zuerst, wenn ein Baum vor einer Mauer steht? |
| 4 | Versuche auf Teams verteilen. Was ändert sich bei 13 Versuchen? | Überprüfbare Aussagen finden. Wie berichtest du sachlich über ein Spiel? |

Es wurden keine Kinder getestet. Die Simulation belegt weder Lernzuwachs noch Konzentration, Hörqualität oder praktische Ausführung. Individuelle Hilfen können die Lösung stark eingrenzen. Ein voller Pfad dokumentiert Abschlüsse und erlaubt keine Aussage über selbstständige Beherrschung.

## Technische Wiederholung

Im Projektordner mit der projektgebundenen Flutter-Version ausführen.

```sh
flutter test --no-pub -r expanded test/discovery_rehearsal_test.dart test/discovery_test.dart
flutter test --no-pub -r expanded
```

Der Gesamtlauf bestand 438 Tests. Der ergänzte Durchlauf mit der zweiten Fehlerprobe bei allen bisherigen Aufgaben bestand alle 16 Profil- und Dateitests. METRIC protokolliert die CSV-Werte, RESULT die bisherigen Aufgaben, EXTRA zusätzliche Abschlüsse und alle Praxisschritte, RETRY die gesonderte Doppelprobe. Der Linux-Test über AT-SPI prüfte Start, temporäres Profil und Mathematiknavigation. Das Installationspaket wurde ausgepackt und mit dem Release-Verzeichnis verglichen. Die Aktualisierung wurde nur simuliert.
