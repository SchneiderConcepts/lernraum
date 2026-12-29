# Lernraum 0.9.4+17 im Konzeptvergleich

**Urteil für die Erprobung**
Die zentralen Lernabläufe sind umgesetzt. Vor dem nächsten Durchgang mit wechselnden Schulstufen sollte die Pausensteuerung korrigiert werden. Für eine Erprobung über mehrere Tage ist entscheidend, wann die App frühere Antworten für Übungsvorschläge heranzieht. Der technische Stand allein belegt weder die Entlastung im Alltag noch dauerhaften Lernerfolg.

Geprüft wurde die native Flutter-App im Stand `1937011`. Maßstab waren die [Auswertung der 18 Projektgespräche](originalchats-abgleich.md), die [Umsetzungsmatrix](konzeptumsetzung.md), die [Architektur und Berichtsregeln](konzept-und-entscheidungen.md) und die jüngeren Beschreibungen zu [Lernzeiten](lernzeiten-und-werkstaetten.md) und [Abenteuerwelten](dino-pfad.md). Die Gesprächsauswertung ist eine Zusammenfassung mit dokumentierten Lücken. Der Browserprototyp, die Website und ältere Installationspakete waren außerhalb der Prüfung.

## Befunde nach Priorität

### 1. Bestätigter Fehler beim Schulstufenwechsel

Eine Begleitperson kann die Stufe am bestehenden Profil ändern. Die Lernzeit bleibt jedoch bei der zuerst verwendeten Stufe, solange die Sitzung für diese Profilkennung besteht. Das kann Pausen verspätet oder zu früh auslösen.

**Reproduktion mit simulierter Uhr**
Ein fiktives Profil in Stufe 4 eine Minute lernen lassen, die Aufgabe verlassen, dasselbe Profil mit Stufe 1 aktualisieren und wieder eine Aufgabe öffnen. Nach zehn weiteren Minuten liefert `breakRemaining` noch `null`. Erst nach insgesamt 50 Minuten beginnt eine zehnminütige Pause. Das neue Limit wäre zehn Minuten. Ob die erste Minute angerechnet wird, ändert den Befund nicht.

[LearningSessionController](../lib/controller/learning_session_controller.dart#L134) legt die Sitzung einmal pro Profilkennung an. [LearningSession](../lib/model/learning_session.dart) übernimmt das Limit einmalig und verwendet es nach jeder Pause erneut. Der [Stufenwechsel](../lib/main.dart#L833) behält die Profilkennung.

**Abnahmekriterium**
Die neue Stufe bestimmt spätestens den nächsten Lernblock ohne App-Neustart. Empfehlung für den laufenden Block ist, bisherige Lernminuten anzurechnen und eine begonnene Pause zu erhalten. Beide Wechselrichtungen, Wechsel in der Pause und unveränderte Zeiten anderer Profile testen.

### 2. Lernvorschläge über mehrere Tage hängen vom Begleitbereich ab

Im laufenden Betrieb berücksichtigt die App neue Antworten. Nach einem Neustart beginnen die Daten für die Vorschläge in Runden und Werkstätten leer. Erst das Lesen des aktuellen Profilberichts im entsperrten Begleitbereich lädt frühere Beobachtungen wieder in die Steuerung. Ein gespeicherter Aufgabenstand ist davon getrennt. Wer morgens direkt weiterübt, kann daher einen fälligen Wiederholungsvorschlag verpassen.

Belege sind die [Speicher im AppController](../lib/controller/app_controller.dart#L341), die [Übernahme beim Lesen](../lib/view/guardian_page.dart#L160), die [Verbindung zum Bericht](../lib/main.dart#L850) und die [Auswahlregeln](../lib/model/learning_progress.dart#L320). Dieser Befund folgt aus dem Code. Der Neustart wurde nicht auf einem Gerät nachgestellt.

**Abnahmekriterium**
Mit identischem fiktivem Verlauf eine fällige Wiederholung vor und nach dem Öffnen des Berichts vergleichen. Festlegen, ob ein selbstständiger Einstieg dieselben Vorschläge liefern soll. Falls ja, einen minimalen lokalen Wiederholungsstand mit eigenen Löschregeln vorsehen. Der Kinderbereich soll weiterhin keinen Bericht lesen können.

### 3. Beim Gerätewechsel reist nur ein Teil des Profils mit

[ProfilePersonalization](../lib/model/profile_personalization.dart) überträgt Begleiter, Lernwelt und Anzeigeoptionen. Abenteuerfortschritt und die separat gespeicherten [Münzen und Gegenstände](../lib/controller/app_controller.dart#L175) fehlen darin. Für die Abenteuer ist das dokumentiert. Ein Gerätewechsel kann sich für Kinder dennoch wie ein Verlust anfühlen.

**Abnahmekriterium**
Vor dem Export den Umfang verständlich benennen. Ein fiktives Profil mit freigeschalteter Stufe, Guthaben und gekauftem Tier exportieren und als neues Profil importieren. Den sichtbaren Unterschied prüfen und über eine Erweiterung entscheiden.

### 4. Lernzeit, Anstrengung und Lernerfolg unterscheiden

Ein offener Lernbildschirm im Vordergrund reicht für den Ablauf des Lernblocks. Außerhalb des ruhigen Modus kann dadurch auch ohne Eingabe eine Münze entstehen. Das entspricht der Regel einer Münze pro Block. Die Münze allein sagt wenig über die aktive Beschäftigung aus. Lesen, Nachdenken und Arbeiten mit Material können ebenfalls ohne Eingabe stattfinden. In der Erprobung prüfen, wie Kinder den Rückblick verstehen. Keine Mindestzahl richtiger Antworten voraussetzen.

Die [README](../README.md#L103) schließt Zeiterfassung noch aus. Präziser wäre die Unterscheidung zwischen lokalem Pausentimer und Leistungsbewertung ohne Zeitdruck.

## Abgleich der übrigen Ziele

| Konzeptziel | Nachweis in der App | Grenze oder nächster Praxistest |
|---|---|---|
| Kindgerechter Einstieg | [Profil](../lib/model/learner_profile.dart) mit Name und Schulstufe, ohne Alter, Geschlecht oder Diagnose. Aufgabenstufe in [Runden](../lib/controller/round_controller.dart#L120) wählbar. | Kann ein Kind selbstständig zu leichteren Grundlagen wechseln und wieder zurückfinden? |
| Aufmerksamkeit und Selbstständigkeit | Schrittweise Anzeige, Vorlesen, Bildhilfen, Lernbegleiter und manuelle Pause. [Integrationstests](../test/integrated_learning_test.dart) und [Pausentests](../test/learning_session_test.dart). | In einer unbekannten Aufgabe beobachten, ob der nächste Schritt ohne Erklärung gefunden wird. |
| Mathematik und Deutsch | 56 Zahlen- und 37 Sprachaufgaben, vier Werkstattverbindungen. 120 Mathe-, 32 zusätzliche Übungs- und 48 Leseaufgaben in den Rundendaten. | Die Aufgabenwerkstatt nutzt Sprachmaterial mit. Katalogzahlen nicht zu einzigartigen Lernerfahrungen addieren. |
| Lehrplan und Transfer | Je 40 Ziele und 200 Aufgaben in Mathematik und Deutsch einschließlich Varianten. [Tests](../test/curriculum_evidence_test.dart) erfassen 296 automatisch prüfbare Aufgaben. 104 bleiben offen. | Fachliche Angemessenheit der Hilfen und zulässigen Lösungen unabhängig prüfen. Offene Arbeiten mit Menschen besprechen. |
| Lernstand und Bericht | [Lernregeln](../lib/model/learning_progress.dart) unterscheiden Unterstützung, selbstständige Lösung, Festigung und Transfer. [Berichtstests](../test/report_overview_test.dart) prüfen die Auswertung. | Im Gespräch prüfen, ob einzelne Fehler, wiederkehrende Schwierigkeiten und Lösungen mit Hilfe verständlich auseinandergehalten werden. |
| Motivation und Wahlfreiheit | Abenteuer, ruhiger Modus, individuelle Figuren und [lokale Belohnungen](../test/world_rewards_test.dart). | Freude, Frustration und freiwillige Pausen getrennt vom Aufgabenstand beobachten. |
| Lokaler Betrieb | Getrennte Profile, [Schreibschnittstelle](../lib/services/observation_writer.dart), geschützter Bericht, Wiederherstellung und Archiv. [Lokale Lernhilfe](../lib/services/learning_companion.dart). | Gerätefreigabe, Offline-Stimme, Sicherungen und plattformübergreifenden Import auf Zielgeräten prüfen. |
| Sprache und Zugänglichkeit | Deutsch (Österreich) und Türkisch für Oberfläche, Hilfe und Begleitbereich getrennt wählbar. Fachtexte bleiben deutsch. [Automatisierte Prüfungen](../test/accessibility_guidelines_test.dart). | [Gerätematrix](barrierefreiheit.md) mit Screenreader, Tastatur, großer Schrift und ohne Stimme durchspielen. |
| Wirksamkeit | [Evaluationsplan](evaluation.md) liegt vor. | Späteres Erinnern und neue Aufgaben unabhängig von Spielzeit und Belohnungen untersuchen. |

## Prüfumfang

Flutter 3.50.3 unter Linux. `flutter test --no-pub -r expanded` ergab 314 bestandene Tests. `flutter analyze --no-pub --no-fatal-infos` ergab 131 Hinweise, darunter 106 zu veralteten Schnittstellen, keine Warnungen oder Fehler. Zusätzlich wurden die lokalen JSON-Kataloge ausgezählt und der Stufenwechsel in einem separaten temporären Controller-Test beobachtet. Dieser Zusatzversuch gehört nicht zur bestehenden Testsuite.

Keine manuelle Geräteabnahme, keine neue Erstellung von Installationspaketen, keine unabhängige Sicherheits- oder Fachprüfung und keine Erprobung mit Kindern. Die Prüfung verändert keine App-Funktion.
