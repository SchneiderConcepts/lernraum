# Lernraum 0.8 im Praxistest

Stand 18. Dezember 2026 · interner Prüfstand 0.8.0+12

## Einstieg mit einem Kind, das noch nicht liest

Für das gemeinsame Ausprobieren ein Profil der ersten Schulstufe wählen. Mit dem Lautsprecher neben **Im Lehrplan stöbern** die Auswahl anhören. Über den Rechner **Mathematik im Lehrplan** öffnen. Unter **Operationen → Dazulegen und wegnehmen** sieht das Kind acht Steine links und fünf rechts. Es hört die Aufgabe. Mit echten Steinen kann es nachlegen, auf die beiden Mengen zeigen und sie zusammenschieben. Die Zahl eingeben und das Häkchen wählen. Auf der nächsten Seite fliegen Vögel weg. Fragen, was sich diesmal verändert, und das Kind die Bewegung mit den Händen zeigen lassen.

Wenn zu viel gleichzeitig zu sehen ist, in **Sprache und Anzeige** die Option **Eine Sache nach der anderen** einschalten. Das Kind hört zunächst den Auftrag. Der Pfeil öffnet die Antwortmöglichkeiten. Über die Lautsprecher sind einzelne Antworten wiederholbar. Lesetexte bleiben beim Start still. Ein Kind darf jederzeit zuhören. Das ist bei der Einschätzung des Lesevermögens zu berücksichtigen. Bei unverständlicher Stimme den Auftrag gemeinsam vorlesen. Das System kann keine außerhalb der App geleistete Unterstützung erkennen.

## Neun Arbeitspakete

| Bereich | Prüffähiger Stand | Grenze |
| --- | --- | --- |
| 1 · Lernstand | 160 zusätzliche Übungsaufgaben mit stabilen Kennungen. Der [Katalogtest](../test/curriculum_evidence_test.dart) durchläuft alle 80 Ziele bis zur Festigung durch Üben und zum Transfer mit Begründung. [Gegenproben](../test/mastery_test.dart) prüfen Wiederholung, Hilfe, Berichtsspanne und Rückschritte. | Zeit- und Fehlerschwellen sind Erprobungsparameter. Aus einer ausgewählten Antwort lässt sich keine freie Schreib- oder Sprechleistung ableiten. |
| 2 · Lernwege und Fehler | Je Ziel eine fachübergreifende Verbindung, zusätzlich zu den bisherigen Voraussetzungen. Die Rückkehr erhält den Entwurf. Die App erkennt unter anderem vertauschte Ziffern, fehlende Nullen und Ergebnisse, die zu einer anderen Rechenart passen. Nach wiederholten Fehlern stehen passende kurze Fragen bereit. | Ein Zahlenmuster lässt mehrere Erklärungen zu. Fachliche Eignung und die Auswahl der Folgeaufgaben prüfen. |
| 3 · Werkstätten | **Mengen entdecken** unterstützt Zerlegen, Vergleichen und Tauschen. **Laute, Wörter und Hörtexte üben** enthält 16 Übungen zu Anlauten, Silben, Wortfamilien und Hörverstehen. Die Erkundung ist ohne Benotung möglich. | Die Aussprache einzelner Laute ist mit Lehrkräften zu prüfen. Konkretes Legematerial und Sprechen mit anderen bleiben wichtig. |
| 4 · Aufgaben und Bilder | 296 geschlossene und 104 offene Aufgaben. 128 Mathematik- und 100 Deutschbeispiele haben passende Materialien. Vier Sachaufgaben der ersten Stufe haben neue Zeichnungen. [Bildtests](../test/counting_piece_test.dart) prüfen die Sichtbarkeit der Einerwürfel am linken Schachtelrand. | Darstellungen umfassen auch Wort-, Rechen- und Musterkarten. Die 80 Zuordnungen belegen keinen vollständigen Kompetenzerwerb. |
| 5 · Individuelle Lernsteuerung | Optionale Trennung von Auftrag und Antwort, hörbare Rückmeldung, freiwillige Hilfen und Rückkehr zur eigenen Aufgabe. Pausen und die Gestaltung der Lernwelt bleiben freiwillig. | Belastung, Verständlichkeit und selbstständige Nutzung beobachten. Keine Diagnose oder Therapieentscheidung. |
| 6 · Zugänglichkeit | [Offline-Vorlesen](audio-offline.md), Bildschirmleser-Erkennung, Hörprobe, Zeigerpositionen, Schaltflächen und [Prüfmatrix](barrierefreiheit.md). | Hilfstechnologien und Stimmen auf allen fünf Zielsystemen mit Nutzenden erproben. Konformitätsprüfung offen. |
| 7 · Sprachen und Wissen | Deutsche und türkische Bedienung, Hinweise und geschützte Lehrplanübersicht mit Filtern nach Fach und Stufe. Die Zuordnung wird aus den ausgelieferten Aufgaben gebildet. Die bestehende Wissensrevision bleibt unverändert. | Unterricht und eingebaute Vorlesefunktion sind deutsch. Redaktionelle Übersetzungsprüfung, Quellenbewertung und Freigabe bleiben offen. |
| 8 · Begleitung und Motivation | Der Lernbegleiter kann auf Wunsch Hinweise und Schritte vorlesen. Er erscheint in der Lehrplanaufgabe nach Schwierigkeiten. Die Gestaltung bleibt auf der Startseite. Eine gelöste Aufgabe nach einem Fachwechsel kann eine Entdeckung in der Lernwelt auslösen. Der geschützte Bericht fasst beobachtete Antwortmuster zusammen. | Eine Häufigkeit erklärt keine Ursache. Keine freien Eingaben oder Hörmitschnitte als Berichtsdaten verwenden. |
| 9 · Fachprüfung, Sicherheit und Evaluation | Technische Prüfungen, getrennte Prüfbögen, [Quellenbericht](fachgrundlagen-0.8.md) und folgender Erprobungsplan. | Die unabhängigen Prüfungen, die Erprobung mit Kindern und die Entscheidung zur Veröffentlichung stehen aus. |

## Fachprüfung vorbereiten

```bash
python3 tool/check_learning_release.py --review dist/pruefung-0.8
python3 -m unittest discover -s tool -p 'test_*.py'
python3 tool/check_curriculum.py --output dist/ris.json
```

Der Export erzeugt neue Dateien und überschreibt keine bearbeiteten Prüfbögen. Für eine erneute Prüfung einen neuen Ausgabeordner wählen. Die Prüfsummen binden die Unterlagen an den Materialstand. Build-Kennung und Commit zusätzlich im Prüfprotokoll vermerken.

1. Zwei unabhängige Fachpersonen lösen die Aufgaben in der App ohne vorherigen Blick in die Lösungen. In `aufgaben.csv` pro ID die eigene Antwort, weitere zulässige Lösungen, Barrieren und Änderungsbedarf festhalten. Die CSV dient als Protokoll. Grafiken, Sortierkarten und Wiedergabe direkt im Build prüfen.
2. Erst danach mit `abgleich.csv` vergleichen. Auch falsche Antworten, Rückmeldung, türkische Tipps, Voraussetzungen, Anwendung und Begründung prüfen. Bei offenen Arbeiten die Prüfschritte anhand verschiedener Beispielantworten durchspielen.
3. Unterschiedliche Einschätzungen durch eine weitere Person klären. Kennung, Build, Befund, Korrektur, Gegenprobe und Freigabe dokumentieren. Aufgaben mit lösungsverratender Grafik, unverständlichem Auftrag oder falschem Schlüssel bis zur Korrektur aus einer Erprobung ausnehmen.

## Unabhängige technische Abnahme

Mit fiktiven Erst- und Zweitprofilen auf jedem Zielsystem offline arbeiten. App sperren und wiederherstellen, Profil wechseln, Transfer manipulieren, beschädigte Sicherung importieren und Zugriffe des Kinderbereichs auf Berichte prüfen. Nach Abbruch, Profilwechsel und Hintergrundwechsel laufende Sprache, temporäre Dateien und Netzwerkverkehr kontrollieren. Auch den Ausfall der Stimme, veränderte Sprachkonfiguration und die Herkunft der separat installierten Python-Pakete prüfen. Ein unabhängiger Sicherheitstest muss Befund, Schweregrad, betroffene Version, Korrektur und Gegenprüfung festhalten. Offene kritische Befunde verhindern die Freigabe.

## Erprobungsplan für den Lesebeginn

Zuerst mit Erwachsenen und fiktiven Profilen prüfen. Für eine Studie mit Kindern vorab Zuständigkeiten, Information, Zustimmung, Abbruchrecht, Datenschutz und gegebenenfalls Ethikprüfung klären. Bei Unbehagen oder Überforderung abbrechen. Keine Sprachaufnahmen oder Klarnamen in der Auswertung.

- **Fragestellung**
  Kann das Kind die verlangte Handlung ohne Entziffern der Aufgabe zeigen und eine Antwort ohne Bedienhilfe abgeben?
- **Ablauf**
  Zwei vergleichbare Sachaufgaben abwechselnd mit automatischer Stimme und mit Vorlesen durch eine vertraute Person anbieten. Reihenfolge und Aufgabenpaare zwischen Teilnehmenden wechseln. In beiden Bedingungen Bilder und freiwillige Wiederholung zulassen. Keine notwendige Hilfe entziehen.
- **Beobachtung**
  Pro Aufgabe getrennt erfassen, ob das Kind die Handlung richtig zeigt, die Bedienung selbst findet und das Ergebnis richtig bestimmt. Wiederholungen, menschliche Hilfen, unverständliche Wörter, technische Ausfälle und Abbrüche getrennt protokollieren. Bei einer späteren Sitzung eine neue, vergleichbare Aufgabe anbieten.
- **Auswertung**
  Vorab Hauptkriterium, Stichprobenplanung und Umgang mit fehlenden Beobachtungen festlegen. Anteile, gepaarte Unterschiede und Unsicherheit berichten. Bedienfehler, Lesefähigkeit und Rechenleistung getrennt auswerten. Eine kleine Erprobung kann Barrieren erkennen. Für Aussagen über Lernwirksamkeit ist eine eigene Studie erforderlich.
