# Lehrplanbezug und Aufgabensprache im Fächerpfad

Stand 28. Dezember 2026. Grundlage sind die Kompetenzbeschreibungen und Anwendungsbereiche im neunten Teil des [österreichischen Lehrplans der Volksschule, Anlage A](https://ris.bka.gv.at/eli/bgbl/1963/134/ANL1/NOR40271469). Die [Hinweise zum Geltungsstand](lehrplan-abgleich.md) beschreiben die stufenweise Einführung. Die Tabelle zeigt ausgewählte Übungsziele. Sie ist keine vollständige Abdeckung aller Kompetenzbereiche.

| Bereich | 1. Schulstufe | 2. Schulstufe | 3. Schulstufe | 4. Schulstufe |
|---|---|---|---|---|
| Sachunterricht | Sinne und Tageslauf beobachten | Tiere am Teich und Berufe vergleichen | Bundesländer und Quellen zur Vergangenheit unterscheiden | Wasserkreislauf erklären und Meinungen erkennen |
| Englisch | Farben und Dinge hören und nachsprechen | Kurze Bitten zu Schulsachen verstehen | Ortsangaben und Tätigkeiten aus Sätzen entnehmen | In Reise- und Alltagssituationen auf Einzelheiten achten |
| Verkehr und Mobilität | Orte am Weg in die richtige Reihenfolge bringen | Haltestellen und Abfahrtszeiten lesen | Umsteigen und Zugänge vergleichen | Fahrten planen und Umfragedaten beurteilen |
| Mathe zum Ausprobieren | Mengen bis 20 und volle Stunden | Bis 100 rechnen und mit dem Lineal messen | Bis 1.000 rechnen und Längen vergleichen | Auch mit vierstelligen Zahlen rechnen und Pläne nutzen |
| Deutsch zum Mitmachen | Anfangsbuchstaben und Reime finden | Mehrzahl bilden und kurze Sätze ordnen | Schreibweisen mit verwandten Formen prüfen | Zeitformen nutzen und Nachrichten passend beginnen |
| Musik | Körperklänge und Pausen nachmachen | Tempo ändern und Klanggeschichten spielen | Einsätze zeigen und Instrumente unterscheiden | Klangverläufe und Zusammenspiel beschreiben |
| Kunst und Gestaltung | Mit Linien, Farbe und Stempeln arbeiten | Gemeinsames Bild planen und Oberflächen vergleichen | Schrift und Blickwinkel untersuchen | Wirkung der Bildfolge und Plakatgestaltung erklären |
| Technik und Design | Papier und Wolle formen und verbinden | Mit Papierstreifen weben und Ton formen | Ein Modell planen und auf Stabilität prüfen | Funktionsprobleme erkennen und Verbesserungen begründen |
| Bewegung und Sport | Bewegungen auf Zeichen ausführen | Spielregeln anpassen und abwechseln | Ballwege beobachten und Kräfte einteilen | Fairness beurteilen und hilfreiche Rückmeldungen geben |

## Was das Kind sieht

Die Aufgabe beschreibt zuerst eine Handlung. Beispielsweise lautet eine Antwort zu „Ein Bild zu zweit“ in der zweiten Schulstufe „Beide zeichnen zuerst ihre Idee.“ Beim Weben fragt die App nach den zwei Schritten, die sich abwechseln. Die Erklärung verbindet oben und unten mit dem Begriff „Gewebe“. In der ersten Schulstufe genügt bei der Uhr der kleine Zeiger. Die Kinder können sich den Auftrag vorlesen lassen.

## Was die App prüft

Die App vergleicht die ausgewählten Antworten, Reihenfolgen oder Zahlen. Ein Praxisauftrag kann darüber hinaus zum Sprechen, Bauen, Gestalten, Musizieren oder Bewegen anregen. Eine Begleitperson kann dabei beobachten, ob das Kind den Auftrag in eigenen Worten erklärt und selbst ausführt. Eine richtige Auswahl allein belegt das noch nicht.

Die [Aufgabenlisten](../lib/model/discovery_tasks.dart) ergänzen die bisherigen Einträge durch [Übungsreihen](../lib/model/l10n/discovery_practice_de_at.dart). Beim Ergänzen bleibt die Reihenfolge der veröffentlichten Aufgaben erhalten. [Katalogtests](../test/discovery_test.dart) prüfen alle Antworten und beide Fehlerstufen. Sie kontrollieren auch ausgewählte schwierige Ausdrücke in den ersten beiden Schulstufen, einschließlich Erklärungen und Praxisschritten. Wie verständlich ein Kind die Texte tatsächlich findet, lässt sich erst beim Ausprobieren feststellen.

## Technische Erprobung am 28. Dezember 2026

Alle zwölf fiktiven Profile im [Durchlauf durch den Fächerpfad](../test/discovery_rehearsal_test.dart) erreichten jeweils 450 von 450 Aufgaben. Pro Stufe lief ein Profil mit 1.024 × 768 und je eines mit 320 × 568 bei 100 und 150 Prozent Schriftgröße. Nach dem Kürzen langer Antworten prüft ein [zusätzlicher Bildschirmtest](../test/discovery_design_test.dart) die Erreichbarkeit der Antwortmitten bei allen 511 Sortier- und Mehrfachwahlaufgaben. Er berücksichtigt auch die Anordnung mit der kürzesten Taste ganz unten. Lange Texte lassen sich weiterhin verschieben. Diese Tests erfassen die Bedienung im Flutter-Testsystem.
