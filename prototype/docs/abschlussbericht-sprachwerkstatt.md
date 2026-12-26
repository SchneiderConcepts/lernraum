# Abschlussbericht zur Sprachwerkstatt

Diese Erweiterung gehört zum privaten Lernraum-Prototyp und baut auf `a39dc72` auf. Die Umsetzung begann mit einem Abgleich der vorhandenen MVC-Struktur, Mathe-Abläufe, lokalen Profile, Service-Worker-Konfiguration und CI. Danach wurden Sprachbausteine und Prüfregeln ergänzt, die Werkstatt integriert und der fächerübergreifende Ablauf getestet. Bereits vorhandene lokale Änderungen zur Leserunde wurden im ursprünglichen Arbeitsbaum belassen.

## Umgesetzte Lernangebote

**Deutsch · Sprachwerkstatt** bietet 18 Originalaufgaben für die 1. bis 4. Schulstufe. Kinder können Buchstaben, Schriftbausteine und Silben zusammensetzen, vorgegebene Wörter in Silben gliedern, Wortzusammensetzungen bilden und Wörter zu Sätzen anordnen. Weitere einzelne Aufgaben behandeln regionalen Wortschatz, Textverständnis, Satzzeichen, Rechtschreibvarianten, eine Wortart im Satz und die Reihenfolge einer Geschichte. Die angezeigte Schulstufe richtet sich beim Einstieg nach dem Profil. Frühere Lernangebote bleiben zugänglich.

Die Aufgabenwerkstatt zeigt den ursprünglichen Auftrag beim Ordnen der Arbeitsschritte an. In der Würfelaufgabe bleiben Anzahl, Farbe, Schachtel und Reihenfolge erhalten. In der Zahlenwerkstatt führt die Zerlegungsaufgabe mit 17 Murmeln freiwillig zum Sprachtraining über die Handlung „verschenken“. Die sprachliche Reihenfolge und der Rechenschritt sind getrennt. Beim Rückweg kann das Kind die ursprüngliche Matheaufgabe bearbeiten. Eine temporär unterbrochene Deutsch-Aufgabe bleibt erhalten.

Beim Ausprobieren entstehen keine bewerteten Antworten. Die anderen Modi bieten Prüfen und lokale Tipps und Beispiele. Pausen und übersprungene Aufgaben werden getrennt von gültigen Versuchen ausgewiesen. Nach wiederholten Schwierigkeiten kann ein freiwilliges Grundlagenangebot erscheinen. Die Begleitpersonenansicht zeigt vorläufige Beobachtungen je Fach und Teilkompetenz ohne Ursachenzuschreibung.

## Architektur, Kompetenzgraph und Wiederverwendung

Die Erweiterung verwendet dieselben MVC-Grenzen, Profile, Regeln für Lernmodi, versionierten Beobachtungen, Lernstandsauswertungen, lokale Anbietergrenze, HTML-Hilfen und Service-Worker-Infrastruktur wie die Zahlenwerkstatt. Die Begleitpersonenansicht teilt sich die Darstellung von Kompetenzbeobachtungen. Die Interaktionslogik zum Anordnen und Verschieben von Bausteinen in `src/model/ordered-tokens.js` arbeitet unabhängig von Deutschregeln. Der fachliche Validator verarbeitet nur die für die Aufgabe erlaubten Elemente. Typisierte Relationen verknüpfen die deutschen Teilkompetenzen ohne Zugangssperren.

Die Konfiguration in `config/language-content.js` verwaltet Aufgaben, Wortressourcen, Stand, Sprache, Quellen und vorläufigen Prüfstatus. `config/workshop-links.js` verbindet `language.instruction.sequencing` über `supports` mit der Mathe-Teilkompetenz `decomposition`. Die gemeinsame Graphprüfung validiert fachübergreifende Beziehungen und die Anwendung prüft, ob der konkrete Übergang auf gültige Aufgaben verweist. Die Regel begründet ein Lernangebot aus dem Aufgabenkontext. Sie deutet Fehler nicht diagnostisch.

Die Strategie wird je Lernziel ausgewählt. Die Startaufgaben verwenden exakte Reihenfolgen, ausdrücklich zugelassene Varianten, einen kleinen lokalen Wortschatz, eine auf das Fragezeichen begrenzte Regel und eine Strukturprüfung für zwei mit „und“ verbundene Hauptsätze. Die Strukturprüfung akzeptiert beide zulässigen Teilsatzreihenfolgen und prüft das Satzzeichen. Der Validator unterstützt zudem ausdrücklich aktivierbare Normalisierung und gekennzeichnete offene oder menschlich zu beurteilende Eingaben. Diese drei Möglichkeiten haben im aktuellen Aufgabensatz keine Eingabemaske. Umlaute und Eszett werden erhalten. Unvollständige Eingaben ergeben keine Leistungsbeobachtung.

## Ausgeführte Prüfungen

| Prüfung | Ergebnis |
| --- | --- |
| Unit- und Integrationstests | 38 von 38 bestanden, davon 14 neu für Sprachdaten, Validierung und Werkstattabläufe. Geprüft sind unter anderem beide Satzstellungen und falsche Reihenfolgen, Varianten, Umlaute und Eszett, unvollständige Antworten, profilbezogene Ereignisse, adaptive Wiederaufnahme mit vergleichbarer Leseaufgabe und manipulierte Anbieterantworten. |
| Chromium 160 gegen `dist/` | 18 von 18 bestanden, davon acht neue Sprachtests und zehn Regressionstests. Der Offline-Test schaltet die Browser-Verbindung ab und stoppt den Testserver. Geprüft sind Tastaturaktionen, alter Profilstand, Sprachfortschritt, Löschung sowie Hin- und Rückweg bei der Murmelaufgabe. |
| Accessibility | Zwei neue ganzseitige axe-Läufe ohne erkannte Verstöße im geprüften Regelsatz. Geprüft wurden helle Darstellung bei 320 px und dunkle Darstellung bei 768 px. Die bestehenden Mathe-Läufe waren ebenfalls erfolgreich. |
| Build und Lieferkette | Formatprüfung, Lint, bestehende Typprüfung, Längen-, Konfigurations- und Lizenzprüfung, statischer Build und actionlint bestanden. npm audit meldete null bekannte Schwachstellen. Gitleaks meldete keine Funde. Die CycloneDX-SBOM führt 83 Entwicklungsabhängigkeiten auf. |

## Fachlicher Stand und verbleibende Arbeit

Der österreichische Lehrplan und die Herkunft der einzelnen Sprachbeispiele wurden geprüft. Die geprüften Einzelbeispiele umfassen `aufwendig/aufwändig`, `Jänner/Januar`, `Straße` und die verwendeten Einstiegssilben. Lernziele, Schwellen, Zuordnungen und die gesamte Aufgabenfolge bleiben bis zur professionellen fachdidaktischen Freigabe und Evaluation vorläufig. Technische Tests zeigen, dass der Prototyp die vorgegebenen Prüfregeln einhält. Sie messen weder Lernerfolg noch vollständige Lehrplanabdeckung. [Fachquellen und Nutzungsrechte](fachquellen-sprachwerkstatt.md)

Die Lautwerkstatt mit geprüften Ausspracheaufnahmen, tatsächliche Laut-Buchstaben-Prüfungen, Hörverständnis, Leseflüssigkeit, freie Textproduktion, breite Wortschatz- und Wörterbuchbestände, weitere Rechtschreibstrategien, produktionsreife Grammatik- und Geschichtenwerkstätten sowie zusätzliche Mathematikverknüpfungen stehen aus. Die einzige bewertete Sprachdarstellung sind derzeit Textbausteine. Die gemeinsame Regel für nachhaltige Festigung setzt mehrere Darstellungen voraus. Die Arbeitsaufträge werden durch geordnete Bausteine und Hilfen bearbeitet. Eine gesonderte Ausführungssimulation gehört zur weiteren Ausarbeitung. Das rechtliche Freigabeverfahren, die Lizenz und gegebenenfalls Anforderungen an Store-Vertrieb, spätere Forschung und externe Verarbeitung gelten aus dem [übergreifenden Prüfstand](fachquellen-und-rechtspruefung.md) fort.

## Datenschutz und Barrierefreiheit

Die Sprachwerkstatt speichert Anordnungen, Sitzungszustand und sparsame Lernereignisse im bestehenden Browserspeicher getrennt nach Profil. Ein entferntes Profil verliert beide Werkstattstände. Der Lernbegleiter empfängt einen fachlichen Hilfetyp und eine Stufe. Die Rückgabe wird auf denselben vorkonfigurierten Hilfeslot begrenzt. Es erfolgt keine externe KI-Verarbeitung, Mikrofonaufnahme oder Tonübertragung. Eine spätere externe Anbindung setzt die vorhandene Sicherheits-, Datenschutz- und Zero-Data-Retention-Prüfung voraus.

Native Schaltflächen ermöglichen die Bedienung durch Antippen und Tastatur. Verschieben, Entfernen und Rückgängig sind ohne Ziehen erreichbar. Die Lesedarstellung ist anpassbar und zählt nicht als fachliche Hilfe. Statusmeldungen und Originalaufträge bleiben als Text verfügbar. Reale Screenreader, Touchhilfsmittel und Erprobungen mit Kindern stehen aus.

## Start

Im Projektverzeichnis `python3 -m http.server 8000 --bind 127.0.0.1` ausführen und [Lernraum auf localhost](http://127.0.0.1:8000) öffnen. Mit einem fiktiven Profil **Deutsch · Sprachwerkstatt** auswählen. Für erneutes Laden ohne Server den ersten Aufruf mit aktivem Service Worker abschließen und danach die gleiche Browser-Adresse verwenden.
