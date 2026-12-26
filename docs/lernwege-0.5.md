# Mathematik und Deutsch in Lernraum 0.5

Die zwei Lernwege erweitern die bisherigen Übungsrunden und Werkstätten. Sie orientieren sich an den [Kompetenzbeschreibungen der österreichischen Volksschule](lehrplan-ziele.md). Die Tabelle zählt ausschließlich die neuen Aufgaben. Die erste Zahl gibt die Gesamtzahl an. In Klammern steht die Anzahl mit automatischer Antwortprüfung.

| Schulstufe | Mathematik | Deutsch | Beispiele für Tätigkeiten |
| --- | ---: | ---: | --- |
| 1 | 24 (16) | 30 (11) | Mengen legen, Strichlisten erstellen, einer Geschichte folgen, mit Mimik und Gestik erzählen |
| 2 | 28 (18) | 30 (14) | Diagramme lesen, Uhrzeiten zeichnen, Wörter zerlegen, Nachrichten überprüfen |
| 3 | 32 (24) | 30 (12) | Schriftlich rechnen, Winkel zeichnen, Texte für ein bestimmtes Publikum überarbeiten |
| 4 | 36 (28) | 30 (13) | Brüche vergleichen, Netze falten, Quellen nutzen, direkte Rede und Satzglieder untersuchen |
| Zusammen | 120 (86) | 120 (50) | 136 geschlossene und 104 offene Aufgaben |

## Ausprobieren

1. Mit einem erfundenen Profil **Im Lehrplan stöbern** öffnen und das Fach wählen. Die Profilstufe ist der Ausgangspunkt. Alle vier Aufgabenstufen bleiben frei zugänglich.
2. Unter Mathematik auf Stufe 4 **Bruchteile sehen und vergleichen** wählen. Zuerst ein Tortenbild lesen, dann Brüche ordnen, einen Anteil berechnen und zuletzt selbst einen Papierstreifen falten. Die Pfeile und die Themenwahl erlauben einen Wechsel ohne bestandene Vorprüfung.
3. Unter Deutsch auf Stufe 4 **Textgattungen vergleichen und Bücher besprechen** öffnen. Eine Textsorte bestimmen, über eine Szene sprechen und den Unterschied zwischen einer Buchseite und einer digitalen Empfehlung untersuchen.
4. Zum Stellenwertverständnis am Start **Zahlenwerkstatt** öffnen. Zehn einzelne Würfel hinzufügen und bündeln. Beim Öffnen zeigt das Bild den Tausch in umgekehrter Richtung. Das Feld und das Dienes-Material stellen denselben Wert anders dar. Die kleinen Würfel, Stangen und Platten werden aus dem aktuellen Materialbestand gezeichnet. Große Anzahlen werden zusammengefasst.

## Was beobachtet wird

Die geschlossenen Formate sind Zahleneingabe, Auswahl und Reihenfolge. Die App prüft die jeweilige Lösung lokal. Der geschützte Bericht erhält bei eingerichteter Aufzeichnung das Ergebnis mit Aufgabe, Kompetenz und Hilfestatus. Das Ergebnis belegt weder den verwendeten Rechenweg noch, ob beim Lösen geraten wurde.

Die übrigen 104 Aufgaben verwenden 75 praktische Aufträge und 29 Schreibaufgaben. Kinder können die Schritte abhaken und mit dem Beispiel vergleichen. Für Sprechen, Zuhören, Handschrift, freies Schreiben und Arbeiten mit Messgeräten ist die Beobachtung durch eine Person wichtig. Einige Aufgaben benötigen Material oder ein Gegenüber. Die App nimmt keine Gespräche auf. Geschriebene Freitexte verschwinden beim Verlassen der Aufgabe. Ein Entwurf je Profil und Fach merkt sich Thema, Aufgabe und unterstützte Eingaben einschließlich der Häkchen. Dieser Zwischenstand ist wie die anderen offenen Übungen für Personen mit Zugang zum Profil sichtbar.

## Was Abdeckung hier bedeutet

Die Kataloge enthalten je einen Lernweg zu allen 80 aufgeführten Kompetenzbeschreibungen. Alle 37 Anwendungsbereiche in Deutsch sind mit mindestens einem Lernweg verbunden. Diese Einteilung bezieht sich auf die regulären Pflichtgegenstände Mathematik und Deutsch. Lehrplanzusätze, etwa für Deutsch als Zweitsprache, sind eigene Gegenstände der weiteren Planung. Ein Lernweg kann mehrere Teilfertigkeiten verbinden. Der Umfang reicht von zwei bis sieben Aufgaben je Ziel. Das ist eine erste Aufgabenbasis zu allen Zielen. Für eine umfassende Unterrichtsreihe sind mehr Wiederholungen, differenzierte Varianten und pädagogische Erprobung erforderlich.

Die beiden Kataloge sind von der früheren Wissensansicht getrennt. Deren allgemeine Quellen und Kompetenzzuordnungen ersetzen die einzelnen Lernziele nicht. Bei einer Lehrplanänderung müssen die Redaktion und die Fachprüfung auch die Lernwege neu prüfen. Die automatisierte RIS-Prüfung übernimmt keine neuen Aufgaben.

## Nachvollziehbarkeit

Die stabilen Zielkennungen in [der Übersicht](lehrplan-ziele.md) entsprechen den Feldern `id` in [Mathematik](../assets/curriculum/math.json) und [Deutsch](../assets/curriculum/german.json). Das Feld `goals` bei Deutsch enthält die zugeordneten Anwendungsbereiche. Die Reihenfolge der Aufgaben ist Teil der gespeicherten Kennungen und soll bei späteren Ergänzungen erhalten bleiben.

Die beiden Aufrufe erzeugen die mitgelieferten Offline-Kataloge aus den redaktionellen Quellen.

```sh
node tool/math_curriculum.mjs
node tool/german_curriculum.mjs
flutter test test/curriculum_content_test.dart test/curriculum_page_test.dart test/curriculum_visual_test.dart
```

## Technischer Prüfstand

Der lokale Lauf unter Linux AMD64 mit Flutter 3.50.3 hat 200 Flutter-Tests und vier Python-Tests bestanden. Die Zeilenabdeckung der erfassten Dart-Dateien lag bei 82,5 Prozent. Die Analyse meldete 66 Hinweise, überwiegend zu veralteten Flutter-Schnittstellen, und keine Fehler oder Warnungen. Die beiden Lernwegkataloge ließen sich unabhängig vom Browser-Prototyp bytegenau neu erzeugen.

Die automatisierten Katalogtests prüfen alle 80 Zielkennungen und alle 37 Zuordnungen zu Anwendungsbereichen. Für jede geschlossene Aufgabe prüfen sie eine vom Katalog abweichende sowie die hinterlegte Antwort. Bei offenen Aufgaben darf das Abhaken keine Leistungsbewertung erzeugen. Diese Tests bestätigen die technische Verarbeitung. Die inhaltliche Richtigkeit der Musterlösungen, die Verständlichkeit der Bilder und der tatsächliche Lernerfolg erfordern eine unabhängige fachliche Prüfung. Die Prüfung mit echten Hilfsmitteln und auf allen Zielgeräten steht aus.
