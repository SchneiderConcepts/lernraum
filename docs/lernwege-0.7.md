# Lernwege in Mathematik und Deutsch

Stand 18. Dezember 2026 · Lernraum 0.7.0+10 · private Erprobung

## Ausprobieren

**Mathematik im Lehrplan → 2. Schulstufe → Zahlen und Daten → Hunderter, Zehner und Einer.** Die Aufgabe fragt nach fünf Hundertern, null Zehnern und sechs Einern. Trage 56 ein. Öffne unter „Andere Wege entdecken“ das Beispiel „Tauschen“. Zehn Zehner werden dort zu einem Hunderter zusammengefasst. Drei einzelne Würfel bleiben übrig. Wähle eine Antwort und prüfe sie. Über „Zurück zu meiner Aufgabe“ bleibt die Eingabe 56 erhalten. Verbessere sie auf 506. „Jetzt selbst ausprobieren“ führt zu einer neuen Situation. Zuerst entscheidest du dich für ein Ergebnis, dann für die Begründung. Erst danach zeigt die App den Lösungsweg.

**Deutsch im Lehrplan → 1. Schulstufe → Rechtschreiben und Sprachbetrachtung → Laute, Silben und Schriftzeichen.** Bei der Frage zum Anfangslaut von „Lampe“ hilft zunächst ein Beispiel mit „Mund“. Bei weiteren Schwierigkeiten vergleicht das Kind die Anfangslaute von „Nase“, „Nest“ und „Maus“. Eine neue Aufgabe fragt nach einem Wort, das wie „Sonne“ und „Suppe“ beginnt. Zur Vertiefung sucht das Kind drei Gegenstände mit gleichem Anfangslaut. Die App zeichnet dabei keine Stimme auf.

## Was wird angepasst?

| Auslöser | Reaktion |
| --- | --- |
| Freie Wahl | Alle Beispiele des Themas können schon vor der ersten Antwort geöffnet werden. Die Hauptaufgabe bleibt zugänglich. |
| Erste falsche Antwort | Ein passendes Beispiel wird direkt angeboten. Die Hilfe bleibt freiwillig. Das bloße Ansehen eines Beispiels führt zu keiner leichteren Aufgabe. |
| Zwei falsche Antworten oder eine Schwierigkeit im Beispiel | Ein kleinerer Einstieg oder eine verknüpfte Grundlage aus einer früheren Schulstufe rückt vor. Bereits selbstständig bearbeitete Grundlagen bleiben wählbar. Noch nicht besuchte, ausdrücklich zugeordnete Schritte kommen zuerst. |
| Rückkehr | Eingabe oder Reihenfolge und derselbe Versuch bleiben erhalten. Die erste Beispielöffnung vor der Lösung einer geschlossenen Aufgabe zählt als Hilfe. Eine korrekt gelöste Beispielaufgabe erzeugt keinen Leistungspunkt. |
| Lösung oder abgeschlossene Selbstkontrolle | Eine andere Anwendung verlangt Antwort und Begründung. Pro Teil stehen zwei Möglichkeiten zur Wahl. Die erste Wahl wird festgehalten. Bei der Auswertung erklärt die App auch, welcher Teil noch nicht passt. |
| Ergebnis der Anwendung | Innerhalb desselben geöffneten Lehrplanbereichs kann das Kind dieselbe Anwendung erneut ansehen. Ein offener Impuls lädt zum Zeigen oder Erzählen ein. Er wird nicht automatisch bewertet. |
| Wiederholte Schwierigkeiten | Mindestens zwei verschiedene Aufgaben mit zuletzt falscher Antwort an mindestens zwei Tagen und mindestens die Hälfte der letzten bis zu sechs verschiedenen Aufgaben führen zu einem Übungsangebot. Die Zuordnung führt von einer Anwendung zurück zur passenden Ausgangsaufgabe. |
| Spätere Wiederholung | Nach mindestens zwei verschiedenen selbstständigen Lösungen kann ab drei Tagen eine Wiederholung vorgeschlagen werden. Angebote bei Schwierigkeiten haben Vorrang. |

Die [Regeln](../assets/workshops.json) sind konfigurierbare Produktentscheidungen. Die kurzfristige Hilfe in einer Aufgabe ist von der längerfristigen Empfehlung getrennt. Die App stellt keine Diagnose. Die [Lernstandsregeln](../lib/model/learning_progress.dart) betrachten für den Transfererfolg nur die erste beantwortete Begegnung je Aufgabenkennung im berücksichtigten Verlauf. Der Status setzt zusätzlich zwei verschiedene selbstständig gelöste Aufgaben voraus. Eine einzelne Auswahl kann auch erraten werden.

## Umfang und Grenzen

| Fach | Lernziele | Ausgangsaufgaben | Geführte Beispiele | Anwendungen mit Begründung und offenem Impuls |
| --- | ---: | ---: | ---: | ---: |
| Mathematik | 40 | 120 | 128 | 65 |
| Deutsch | 40 | 120 | 100 | 57 |
| Gesamt | 80 | 240 | 228 | 122 |

Alle 200 Runden- und Übungsaufgaben aus den Bereichen Mathematik und Lesen haben eine Verknüpfung zum Lehrplan. In der 1. Schulstufe gibt es für jede Aufgabe einen kleineren Einstieg innerhalb der Stufe. In den Stufen 2 bis 4 ist für jede Aufgabe ein früheres Beispiel hinterlegt. Bei 27 der 228 Beispiele ergänzen eigens zugeordnete Abbildungen und Lesematerialien den Text. Dazu gehören Stellenwertmaterial, Bruchteile, Wortbausteine und gegliederte Lesestreifen.

Eine Anwendung kann mehreren Aufgaben eines Ziels dienen. Für 42 zusätzliche Varianten sind die auslösenden Aufgaben einzeln angegeben. So üben Kinder nach einer Subtraktion im Zahlenraum 100 den Ausgleich beim Weggeben von Perlen. Nach einer Division bilden sie Vierergruppen. Die pädagogische Eignung der Zuordnungen und der falschen Antwortmöglichkeiten ist noch zu prüfen. Die Anzahl der Beispiele belegt weder vollständige Beherrschung einer Kompetenz noch vollständige inhaltliche Lehrplanabdeckung.

Praktische, mündliche und kreative Leistungen bleiben der Selbstkontrolle und dem Gespräch mit Menschen vorbehalten. Die getrennte Anwendung prüft jeweils einen begrenzten Aspekt. Anweisungen zur Bedienung und allgemeine Hinweise sind deutsch und türkisch vorhanden. Unterrichtstexte, Beispiele, Begründungen und Vorlesesprache bleiben deutsch. Für Lautaufgaben ist eine menschliche Aussprachekontrolle wichtig.

## Fachliche Orientierung

Die Zuordnung folgt dem [österreichischen Lehrplan, Anlage 1](https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Anlage=1&Gesetzesnummer=10009275) und der [Zielübersicht](lehrplan-ziele.md). Bei Mathematik orientieren sich kleinschrittige Erklärungen und der Wechsel zwischen Gegenständen, Bildern und Zahlen am [IES-Leitfaden zu Mathematik in der Grundschule](https://ies.ed.gov/ncee/wwc/PracticeGuide/26). Das Zusammenspiel aus Beispiel, eigener Bearbeitung, Begründung und zeitlich versetztem Abruf greift den [IES-Leitfaden zur Gestaltung von Lernzeit](https://ies.ed.gov/ncee/wwc/PracticeGuide/1) auf.

Lautarbeit und das Lesen zusammenhängender Texte beziehen sich auf die [IES-Lesegrundlagen für die frühen Schuljahre](https://ies.ed.gov/ncee/wwc/PracticeGuide/21). Planung und Überarbeitung eigener Texte orientieren sich am [IES-Leitfaden zum Schreiben](https://ies.ed.gov/ncee/wwc/PracticeGuide/17). Die englischsprachigen Leitfäden geben allgemeine Anregungen. Für die deutschsprachigen Inhalte, die Schwellen und die App selbst liegt kein Wirksamkeitsnachweis vor.

## Pflege, Datenschutz und Prüfung

- [Mathematik](../assets/paths/math.json) und [Deutsch](../assets/paths/german.json) verwenden die Zielkennung als Schlüssel. Eine Zeile in `routes` enthält Titel, Beispiel, Frage, passende Antwort, Ablenkantwort und Erklärung. `transfer` und `reason` verwenden jeweils die letzten vier Felder. `reflect` enthält den offenen Auftrag. Die Reihenfolge der angezeigten Antworten wird je Versuch bestimmt.
- `variants` enthält weitere Anwendungen mit nullbasierten Aufgabenindizes in `tasks`. Die Grundanwendung hat die Kennung 1. Neue Varianten hinten anfügen, damit gespeicherte Kennungen stabil bleiben. Bei einer fachlich geänderten Aufgabe auch die Kennung versionieren.
- Die [Verknüpfungen](../assets/paths/links.json) enthalten für jede Aufgabe den primären Weg in `focus`, gegebenenfalls den kleineren Einstieg in `starter` und die frühere Grundlage in `previous`. Unter `rounds` steht je Rundenkennung ein Ziel mit Aufgabenindex. Die Indizes beziehen sich immer auf die Quelldatei.
- Der lokale Bericht erhält für die Anwendung ein gemeinsames Ergebnis, keine gewählten Antworttexte, Begründungstexte oder freien Äußerungen. Eine ausstehende Begründung bleibt nur im aktuell geöffneten Bereich erhalten. Die flüchtige Empfehlung nutzt Beobachtungen aus der laufenden Sitzung und gegebenenfalls aus dem entsperrten Verlauf. Der Aufruf aus einer Runde oder Empfehlung verwendet einen separaten Übungsbereich und überschreibt keinen gespeicherten Lehrplanentwurf.
- [Ablauftests](../test/learning_paths_test.dart) prüfen alle Zuordnungen, Ergebnisregeln, unterbrochene Speicherung, Wiederholung und Rückkehr. [Mathematikmaterial](../test/path_material_test.dart) und [Sprachmaterial](../test/path_language_material_test.dart) haben eigene Darstellungsprüfungen. Für die Freigabe bleiben Fachprüfung in Österreich, Erprobung mit Kindern und die [Geräteprüfungen](barrierefreiheit.md) einschließlich tatsächlicher Sprachausgabe offen.
