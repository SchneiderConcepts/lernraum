# Abschlussbericht zur Zahlenwerkstatt

Stand 13. Dezember 2026. Dieser Entwicklungsstand gehört zum privaten Lernraum-Prototyp.

## Umgesetzter Umfang

Die Zahlenwerkstatt ergänzt die bestehenden Mathe-Übungsrunden. Kinder aller vier Schulstufen können Einer hinzufügen und wegnehmen, dezimal bündeln und entbündeln und Werkstattaktionen rückgängig machen. Der Gesamtwert und die verknüpften Darstellungen ändern sich nach denselben mathematischen Regeln. Die Werkstatt bietet Ausprobieren, angeleitetes Entdecken, Üben und Überprüfen. Ein freiwilliges Grundlagenangebot kann nach wiederholten Schwierigkeiten zur Bearbeitung einer verwandten Aufgabe und zurück zur ursprünglichen Aufgabe führen.

Fortschritt, ausgewählte Einstellungen und Lernbeobachtungen werden pro lokalem Profil wiederhergestellt. Die Begleitpersonenansicht zeigt die Beobachtungen nach Teilkompetenzen. Der lokale Lernbegleiter bietet vorbereitete Tipps und Beispiele. Der statische Programmcode kann nach einem vollständigen Erstaufruf aus dem Browsercache erneut geladen werden.

## Repository, Entscheidungen und Annahmen

Die Ausgangsbasis war `77f87b4` auf `lernraum/main`. Die vorhandene statische MVC-Architektur bleibt Grundlage. Werkstattmodell, Lernstand, Ablauf, Texte und lokale Browser-Anbindung haben eigene Zuständigkeiten. Node.js und die Entwicklungsabhängigkeiten dienen Build und Prüfung. Die Laufzeitanwendung besteht aus statischen Dateien. Siehe [Architekturentscheidung](adr/0001-statische-mvc-werkstatt.md) und [Modell- und Konfigurationsreferenz](werkstatt-und-kompetenzmodell.md).

Die Arbeit wurde aus dem eingecheckten Stand isoliert. Die vorgefundenen lokalen Änderungen zur Leserunde und das separate PDF gehören zum ursprünglichen Arbeitsbaum. Zielrepo ist das vorhandene private `SchneiderConcepts/lernraum`. Der bestehende Profilbestand und die Alpha-Mathe-Runden wurden als Kompatibilitätsbasis verwendet.

Die praktische Reichweite endet bei 1.000. Die Startwerte 20, 100, 1.000 und 1.000 für Schulstufen 1 bis 4 sind eine UX-Entscheidung auf Grundlage des Lehrplanabgleichs. In der 4. Schulstufe dient die Werkstatt der Wiederholung. Bewertungszustände, Schwellen und Graphbeziehungen sind vorläufige Projektannahmen.

## Lokale Prüfergebnisse

| Prüfung | Ergebnis |
| --- | --- |
| Unit- und Integrationstests | 24 von 24 bestanden. Der Wertebereich 0 bis 1.000 wurde vollständig gegen Stellenwert- und Bündelungsinvarianten geprüft. Zusätzlich wurden Graph, deterministische Aufgaben, Undo, Lernregeln, lokale Daten und Anbieterantworten geprüft. |
| Chromium 160 gegen `dist/` | 10 von 10 bestanden. Geprüft wurden die Alpha-Runde, Tastaturfokus, der Grenzfall 1.000, verknüpfte Darstellungen, Lernmodi, adaptive Rückkehr, Profiltrennung, Löschung aus einem zweiten Tab und Nutzbarkeit nach dem Abschalten des Webservers. |
| Automatisierte Accessibility-Prüfung | Zwei ganzseitige axe-Läufe, in heller Schachtelansicht bei 320 px und im dunklen angeleiteten Modus bei 768 px. Null erkannte Verstöße im geprüften Regelsatz. |
| Build und statische Prüfungen | Statischer Build, ESLint mit ausgewählten MVC-Grenzprüfungen, Formatprüfung, TypeScript-Strict-Check des JSDoc-Zahlenmodells, Dateilängen- und Lizenzprüfung sowie actionlint bestanden. |
| Lieferkette und Geheimnisse | npm audit meldete null bekannte Schwachstellen. Gitleaks meldete für die geprüfte Historie und die vorgemerkten Änderungen keine Funde. Die CycloneDX-SBOM führte 83 Entwicklungsabhängigkeiten auf. |

## Sicherheits-, Datenschutz- und Accessibility-Stand

Die Lösungen werden deterministisch geprüft. Der Lernbegleiter kennt fachlichen Hilfetyp und Stufe. Die Rückgabe ist auf vordefinierte lokale Hilfen begrenzt. Es gibt keine produktive externe Provider-Anbindung. Profile und Fortschritte liegen im lokalen Browser-Speicher. Wer Zugriff auf dasselbe Browserprofil hat, kann auf die lokalen Daten zugreifen. Weitere Schutzgrenzen sind in [Datenschutz und Sicherheit](datenschutz-und-sicherheit.md) beschrieben.

Die Werkstatt verwendet native Bedienelemente, semantisch beschriftete Darstellungen und Statusmeldungen, Tastaturbedienung und Unterstützung für reduzierte Bewegung. Automatisierte Accessibility-Prüfung deckt ausgewählte Zustände ab. Reale Hilfsmittel, weitere Browser, Touch und fachliche Gebrauchstauglichkeit sind Teil der ausstehenden Prüfung.

## Grenzen, offene Entscheidungen und nächste Schritte

Die fachliche Sichtung der Originalaufgaben und Hilfen, Überprüfung der Lernstandsregeln und wissenschaftliche Evaluation stehen aus. Die derzeitigen kurzen Aufgabenfolgen bilden ausgewählte Grundlagen ab. Weitere Lerninhalte, der Zahlenraum bis 1.000.000 und zusätzliche Werkstätten folgen einzeln. Im Prototyp sind im aktuellen Werkstattzustand höchstens 40 Schritte rückgängig und pro Profil bis zu 240 Lernereignisse lokal verfügbar. Bündeln und Entbündeln erfolgen über Schaltflächen. Für veraltete Regel- oder Aufgabenfassungen ist ein Migrationskonzept nötig. Ein Moderationskonzept für frei gewählte Profilnamen ist vor einer Freigabe offen. Die Rechts- und Lizenzentscheidung vor externer Veröffentlichung sowie die Prüfung einer späteren produktiven Hosting- oder KI-Anbindung sind offen. [Quellen und offene Rechtsprüfung](fachquellen-und-rechtspruefung.md) · [Roadmap](entwicklungsplan.md)

## Lokal starten

Im Projektverzeichnis `python3 -m http.server 8000 --bind 127.0.0.1` ausführen und [Lernraum auf localhost](http://127.0.0.1:8000) öffnen. Mit einem fiktiven Profil die Zahlenwerkstatt auswählen. Nach dem Erstaufruf dieselbe Adresse verwenden, damit Browserdaten und Cache diesem Origin zugeordnet bleiben. Die Reproduktion der Entwicklungsprüfungen steht in [Entwicklung und Qualität](entwicklung-und-qualitaet.md).

## Erweiterung um Deutsch

Die weitere Umsetzung, Anschluss an Mathe-Textaufgaben und neuen Prüfergebnisse stehen im [Abschlussbericht der Sprachwerkstatt](abschlussbericht-sprachwerkstatt.md).
