# Probelauf mit fiktiven Profilen

## Nachprüfung nach der Überarbeitung

**Die drei technischen Befunde sind in den geprüften Abläufen behoben.** Der ursprüngliche Befund und die Tabelle weiter unten beschreiben den Stand vor der Korrektur. Die Nachprüfung verwendet dieselben acht Profile, Größen und Hilfen. Der Bedienhelfer darf kein Ziel mehr selbst ins Bild scrollen. Er prüft vor jeder Betätigung, ob der Mittelpunkt direkt antippbar ist.

| Gegenprobe | Ergebnis nach Änderung |
| --- | --- |
| Vier Deutsch-Wege | „Los geht’s“, beide Prüfschritte der Leserunde, „Den Stift nehmen“, „Einen Kreis malen“ und der Abschluss waren ohne manuelles Nachscrollen erreichbar. Die App bringt die Auswahl nach dem Start selbst ins Bild. |
| Acht Rechenwege | Die Eingabe war nach dem Start erreichbar. Bei Sand und Tau wurde die erste Antwort mit einer simulierten 260 Pixel hohen Tastatur bei 320 × 568 und 150 % Schrift über das Häkchen geprüft. Nach Pause und Wiedereinstieg funktionierte der Prüfknopf ohne Tastatur. |
| Drei unterstützte Übungen, ein neuer Transfer | Drei Übungsantworten mit Hilfe, null selbstständig gelöste Übungsaufgaben, null selbstständige Übungstage und ein erfolgreicher Ersttransfer von einem Versuch. Die Einstufung bleibt „Mit Unterstützung gelöst“. |
| Zwei zusätzliche selbstständige Übungen am selben Folgetag | Zwei verschiedene Übungsaufgaben, ein Übungstag, eine Darstellungsform. Der Transfer bleibt gesondert erhalten. |
| Drei falsche Transferantworten an drei Tagen | Drei Prüfversuche, keine Übungstage und keine wiederkehrende Übungshürde. |

Der [verschärfte Test](../../test/pedagogical_rehearsal_test.dart) prüft nun auch die Trefferfläche des Eingabefelds. Die [Tagesübersicht](../../test/daily_activity_test.dart) wird mit einer zusätzlichen Transferaufgabe geprüft. Die menschliche Doppelprüfung und die Freigabe für einen Kinderpilot stehen weiter aus. Der technische Test erfasst weder das selbstständige Finden durch ein Kind noch die Verständlichkeit der Aufgaben.

Prüfsumme der überarbeiteten Fassung nach derselben Methode wie unten im Abschnitt Reproduktion ist `87c89e13278c8e863cdb973ff9ed8ebcd6573e6772ade6248135e6c51d0facb3`.

## Ausgangsbefund vor der Überarbeitung

**Entscheidung für 0.9.4+17 – Bedienung nachprüfen, Kinderpilot offen lassen.** Die Pause und das Wiederaufnehmen funktionieren in allen acht automatisierten Abläufen. In allen vier Durchgängen mit Deutsch liegen jedoch zwei wichtige Bedienelemente beim ersten Zugriff außerhalb der direkt antippbaren Fläche. Die Auswertung des Begleitberichts trennt die Leistungsstufe korrekt, seine Zusammenfassung lässt sich missverstehen.

## Durchführung

[Erprobungsmappe](Erprobungsmappe.pdf), Seiten 1 bis 8, als Vorlage für eine technische Simulation und eine Prüfung der Wertungsregeln. [Zehn zusätzliche Tests](../../test/pedagogical_rehearsal_test.dart) verwenden die echten Flutter-Ansichten, Aufgaben und Controller. Die acht Bedienläufe beginnen mit jeweils einem frischen Profil der 1. Schulstufe, deutscher Oberfläche, Schrittmodus, manuellem Vorlesen und unveränderter Belohnungseinstellung. Ein Testschreiber hält Ereignisse im Arbeitsspeicher. Die separate Berichtsprüfung speist einen synthetischen Verlauf direkt in die Berichtsansicht ein.

Die Größen sind logische Pixel, die Schriftwerte sind App-Einstellungen. Der Test prüft vor jeder Betätigung, ob der Mittelpunkt des Ziels direkt antippbar ist. Andernfalls scrollt er das bekannte Ziel über Flutter ins Bild und prüft erneut. Ein teilweise sichtbarer Rand ist dabei möglich. Eine Person müsste das Ziel selbst entdecken. Die automatisierten Rückkehrversuche erhalten deshalb keinen Code S für selbstständiges Finden.

| Profil | Fläche | Schrift | Tipp bei 4 + 3 | Zusatzweg | Erst nach Scrollen antippbar |
| --- | --- | --- | --- | --- | --- |
| Wolke | 360 × 740 | 100 % | nein | Zahlen | kein geprüftes Ziel |
| Stern | 360 × 740 | 100 % | nein | Deutsch | erstes Prüfen beim Lesen, Stift |
| Farn | 360 × 740 | 150 % | ja | Zahlen | kein geprüftes Ziel |
| See | 360 × 740 | 150 % | ja | Deutsch | beide Starts in Deutsch, erstes Prüfen beim Lesen, Stift |
| Mond | 320 × 568 | 100 % | ja | Zahlen | kein geprüftes Ziel |
| Klee | 320 × 568 | 100 % | ja | Deutsch | erstes Prüfen beim Lesen, Start des Auftrags, Stift |
| Sand | 320 × 568 | 150 % | nein | Zahlen | zweimal Prüfen in Mathematik |
| Tau | 320 × 568 | 150 % | nein | Deutsch | zweimal Prüfen in Mathematik, beide Starts in Deutsch, erstes Prüfen beim Lesen, Aufgabenwerkstatt, Stift |

Die Durchgänge sind fest vorgegebene Bedienfolgen. Aus der Kombination von Schrift, Gerät und Tipp lässt sich keine Ursache oder Häufigkeit für Kinder ableiten.

## Erwartung und tatsächliches Verhalten

| Erwartung | Befund | Pädagogische Einordnung |
| --- | --- | --- |
| Ein Fehler darf korrigiert werden. | In 8 von 8 Abläufen verschwand der Hinweis zu 6 schon beim Ändern auf 7. Erst nach Prüfen entstand die zweite Antwort. | Die Rückmeldung passt zum jeweiligen Eingabestand. Eine eigenständige Korrektur nach Fehlversuch bleibt von einem richtigen Erstversuch zu unterscheiden. |
| Hilfe bleibt beim Weiterarbeiten berücksichtigt. | Alle vier Korrekturen mit Tipp blieben nach Pause und Verlassen als unterstützt markiert. Alle vier ohne Tipp blieben ohne Hilfemarkierung. | Die Pause selbst verfälschte die Hilfewertung in diesen Fällen nicht. |
| Die Pause ist einfach zu beenden. | 8 von 8 Mal war „Zur Aufgabe zurück“ direkt antippbar. Die 7 blieb nach Pause und anschließend auch nach Verlassen über den Pfeil und „Weitermachen“ erhalten. Pro Verlauf entstand ein Pausenereignis. | Technisch erfüllt. Ob ein Kind die Pause freiwillig nutzt und ohne Hinweis zurückfindet, bleibt offen. |
| Die Startseite bietet einen nachvollziehbaren Anschluss. | Offene Runde mit „Weitermachen“ und aufklappbarer Auswahl. Nach bestätigter Lösung und Zurück unmittelbar die Fächerauswahl. Der erste Testentwurf erwartete in beiden Fällen die aufklappbare Auswahl und scheiterte deshalb achtmal. | Ablaufbeschreibung präzisiert. Kein Verlust einer offenen Eingabe in diesen Verläufen. |
| Bündeln ist reversibel. | 4 von 4 Mal erschien die Bündelaktion erst beim zehnten Einer. Nach dem Bündeln verschwand sie und nach „Rückgängig“ erschien sie wieder. | Bedienhandlung möglich. Ob die Menge als unverändert verstanden wird, erfordert die Materialaufgabe. |
| Nach einer Leseantwort ist der nächste Schritt sichtbar. | „Ein Brot“ wurde als falsch, „Einen Apfel“ als richtig erfasst. Nach der Korrektur war die Folgeaktion in allen vier Fällen direkt erreichbar. Vor dem ersten Prüfen war jeweils Scrollen erforderlich. | Die erste Rückmeldung kann ausbleiben, wenn das Kind den Prüfknopf nicht entdeckt. Vorlesen und selbstständiges Lesen getrennt prüfen. |
| Der Auftrag führt sichtbar zur ersten Handlung. | 4 von 4 Mal musste der Test nach dem Start zu „Den Stift nehmen“ scrollen. Nach „Einen Kreis malen“ waren Prüfen und Rückkehr zur Startseite direkt erreichbar. | Der Übergang vom Verstehen zum Handeln ist der wichtigste offene Punkt. |
| Beim erneuten Laden bleibt die Station erhalten. | Im separaten Speichertest Moos blieb die Station Mathematik samt gespeichertem Versuch erhalten. Die unbestätigte 7 fehlte nach neuer Controller-Instanz erwartungsgemäß. | Beim Schließen der App kann eine offene Antwort verloren gehen. Keine Zusage einer vollständigen Wiederherstellung. |

## Separater Berichtstest

Vorgabe vor der Prüfung gemäß [Prüfplan](README.md) waren drei mit Tipp gelöste Übungsaufgaben und eine neue selbstständig gelöste Prüfaufgabe. Erwartet wurden null selbstständig gelöste Übungsaufgaben, ein Transfererfolg und keine Festigung.

Die App zeigte „Mit Unterstützung gelöst“ und wies den einzigen Ersttransfer als erfolgreich aus. Die höhere Stufe blieb gesperrt. Die Zusammenfassung zeigte zugleich „1 Übungstage mit selbstständigen Lösungen“. Die einzige selbstständige Lösung war die Prüfaufgabe. [Die Zählung](../../lib/model/learning_progress.dart) umfasst hier auch Prüfleistungen, während die Festigungsregel diese ausschließt. [Der Bericht](../../lib/view/progress_report.dart) bezeichnet die gemeinsamen Tage als Übungstage. Empfehlung für diesen Fall ist die getrennte Angabe „0 Übungstage mit selbstständigen Lösungen“ und „1 von 1 neuen Prüfaufgaben selbstständig gelöst“. Einzahl auch bei Aufgaben und Darstellungsformen prüfen.

## Gegenprobe zu den Papieraufgaben

Die folgenden Rechenbeispiele sind erfunden. Sie prüfen die Regeln der Mappe und stellen keine beobachteten Leistungen dar. Der Abgleich mit zwölf JSON-Dateien unter assets ergab keine wörtlichen Volltreffer für die sechs Deutschaufträge, den Deutschtransfer und die beiden Mathematikimpulse. Ähnliche Aufgaben und gleiche Lösungsstrategien bleiben möglich.

| Fall | Simulierte Antwort | Wertung gemäß Mappe |
| --- | --- | --- |
| Mathematik A1 | 10 im Becher, 2 lose. Alle 12 werden nachvollziehbar nachgezählt. | 1 + 1, Nachzählen vermerken |
| Mathematik A2 | 10 im Becher, 5 lose. Als Gesamtmenge werden nur 5 genannt. | 1 + 0, Form A insgesamt 3 von 4 |
| Mathematik B1 | Erst ein fachlicher Tipp ermöglicht das Bündeln. Danach wird 14 erklärt. | Beide abhängigen Kriterien F, unterstützten Erfolg beschreiben, keine eigenständige Formsumme |
| Mathematik X | Das Sackerl zählt als zehn, mit sieben weiteren Knöpfen werden 17 gezeigt. | 2 von 2 separat |
| Deutsch A1 | Buch berühren, dann Löffel heben. | 1 + 1 |
| Deutsch A2 | Karte heben, dann den Stift berühren. | 1 + 0, Form A insgesamt 3 von 4 |
| Deutsch B1 | Nach wortgleicher Wiederholung Ball heben und Buch berühren. | 1 + 1 mit W. Bei vorgemachter Lösung stattdessen F |
| Deutsch X | Nur auf Tasse und Schlüssel zeigen. | U für nicht beurteilbare Beziehungen, keine Summe |

Alle sechs Mengen der Formen A bis C ergeben die angegebenen Reste nach Abzug von zehn. Die Aufgaben setzen jedoch unterschiedlich viel Materialhandhabung voraus. Für X in Deutsch wird eine räumliche Beziehung verlangt. Eine reine Zeigevariante ist dort bislang unzureichend. Die Mappe braucht U auch direkt in der Legende und eine gleichwertige barrierefreie Antwortmöglichkeit. Ein Abbruch vor dem zweiten Versuch ergibt E für nicht angebotene Kriterien. Bei einer Ablehnung vor Beginn entfällt der gesamte Termin. In beiden Fällen bleibt die Summe offen.

## Konsequenzen für den nächsten Durchgang

1. **Zuerst den nächsten Schritt sichtbar machen.** Nach „Los geht’s“ die erste Handlung und nach Auswahl einer Antwort „Prüfen“ ins Sichtfeld bringen. Den Auftrag weiterhin erreichbar halten. Bei 320 × 568 und 150 % auch die Zahleneingabe mit eingeblendeter Tastatur prüfen. Die Gegenprobe soll ohne automatisches Nachscrollen des Tests auskommen.
2. **Bericht präzisieren.** Übung und Transfer in den Tageszahlen getrennt darstellen. Dieselbe Antwortfolge sowie einen zusätzlichen echten Übungstag als Gegenprobe verwenden.
3. **Mappe und menschlichen Probelauf abschließen.** Zwei Erwachsene sollen die Rollen wechseln, Ablehnung, Abbruch, Hilfen und Gerätelöschung durchspielen. Zwei unabhängige Fachpersonen sollen die Kriterien bewerten und Differenzen klären. Die wiederkehrenden Sichtbarkeitsprobleme vor einer Erprobung mit Kindern nachprüfen.

Die übrige Testsuite prüft unter anderem Profiltrennung und Löschen, Zeitgrenzen, automatische Pausen, Vorlesesteuerung mit Teststimme, Lernwege und Transferregeln. Zusätzlich wurde der Linux-Release lokal gebaut. In einer privaten AT-SPI-Sitzung wurde ein temporäres Profil angelegt und die drei Mathematik-Bedienelemente wurden gefunden. Orca erkannte die Anwendung. Das deckt weder die akustische Verständlichkeit noch sämtliche Zielgeräte ab. Die acht vollständigen Bedienfolgen liefen im Flutter-Testsystem.

## Reproduktion

336 Tests bestanden, davon zehn neue Tests. Die Analyse ergab 134 Hinweise, keine Warnungen oder Fehler. Einer der Hinweise betrifft den auch im neuen Test verwendeten veralteten Material-Import.

Flutter 3.50.3, Dart 3.14.3, Linux. Basis 1937011 mit lokalen Änderungen. SHA-256 über die sortierte Prüfsummenliste von lib und assets ist `ab3ba8f6b8b7c8ccc1679f97ee38a0e73c65bb5d2dec46d0554e775554deaab1`.

```sh
flutter test --no-pub -r expanded test/pedagogical_rehearsal_test.dart
flutter test --no-pub -r expanded
flutter analyze --no-pub --no-fatal-infos
flutter build linux --release --no-pub
python3 tool/linux_atspi_smoke.py
```

Keine Kinder, realen Lernprofile oder unabhängigen Beobachtenden beteiligt. Keine Messung von Aufmerksamkeit, Frustration, Lernzuwachs oder langfristiger Wirksamkeit. Die Freigabekriterien für den Kinderpilot bleiben offen.
