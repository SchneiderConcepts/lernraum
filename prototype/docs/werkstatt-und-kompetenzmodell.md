# Werkstatt und Kompetenzmodell

## Architektur

| Bereich | Verantwortung |
| --- | --- |
| `config/` | Lehrplan, Zahlenräume, Aufgaben, vorläufige Kompetenzen, Beziehungen und Regelversionen. Sprachressourcen liefern Texte für die Werkstatt. |
| `src/model/` | Basiseinheiten, Stellenwerte und Transformationen, deterministische Bewertung, Prüfung des Kompetenzgraphen und Modell für Lernbeobachtungen. |
| `src/services/` | Ablauf aus Regeln und Werkstattzustand, Auswahl eines Grundlagenangebots, Anbietergrenze für freigegebene lokale Hilfetexte. |
| `src/controller/` | Benutzereingaben, Navigation, lokale Speicherung und Übergabe des Zustands an die Ansichten. |
| `src/view/` | Interaktion über native Browser-Steuerelemente und Darstellung als Schachteln, Mengenfeld, Zahlenstrahl, Stellenwerttafel oder symbolische Zahl. |

```mermaid
flowchart LR
  Person[Kind oder Begleitperson] --> View[Ansicht]
  View --> Controller[Controller]
  Controller --> Service[Werkstattdienst]
  Service --> Model[Fachmodell und Beobachtungsregeln]
  Service --> Config[Konfiguration]
  Controller --> Storage[Lokaler Browserspeicher]
  Controller --> View
  Model -. gemeinsame Darstellung .-> View
```

Das Werkstattmodell zählt Einer, Zehner, Hunderter und Tausender. Bündeln und Entbündeln erhalten die Summe. Die Stellenwerte und die bildlichen Darstellungen werden aus demselben Zustand berechnet. Die Boxen halten auch nicht vollständig gebündelte Zustände fest. Die Zahl 47 kann dadurch als Gesamtwert erhalten bleiben, während eine Zehnerschachtel geöffnet wird. Beim automatischen Bündeln tauscht das Modell beim Hinzufügen eines Einers vollständige Zehnergruppen um. Die manuelle Variante macht den Tausch zu einem eigenen Schritt.

## Modi und Beobachtung

- **Freies Entdecken** bietet Arbeit mit der Darstellung ohne Leistungsversuche. Die lokale Aufzeichnung kann eine Erkundungsaktivität anzeigen.
- **Angeleitet entdecken** verbindet Aufgaben und wieder aufrufbare Hinweise beziehungsweise Beispiele. Die fachlich verwendete Hilfe wird bei der nächsten Aufgabe erneut ermittelt.
- **Üben** bietet Aufgaben mit Rückmeldung und freiwilliger Hilfe. Kinder können bei Schwierigkeiten ein Grundlagenangebot wählen und zur ursprünglichen Aufgabe zurückkehren.
- **Überprüfen** ergänzt eigene Aufgaben für Transferbeobachtungen. Die Antwortprüfung bleibt deterministisch.

Lernbeobachtungen speichern Aufgabe und Kompetenz, Werkstatt- und Regelversion, Modus, Darstellung, Hilfeart, Ergebnis und lokalen Kalendertag. Pausen und übersprungene Aufgaben werden getrennt von gültigen Versuchen ausgewiesen. Die Begleitpersonenansicht zeigt vorläufige Beobachtungen pro Teilkompetenz. Aus verschiedenen selbstständig bearbeiteten Aufgaben, Darstellungen, Tagen und Transferaufgaben entstehen technische Entwicklungszustände. Die Schwellenwerte dienen der Erprobung. Eingabegeschwindigkeit, Theme, Tastaturbedienung und assistive Technik fließen nicht in die Regeln ein. Bei einer Aufgabe können ausdrücklich lösungsgebende Darstellungen als fachliche Hilfe erfasst werden.

## Konfiguration ändern

- Name und bestehende App-Inhalte sind in `config/content.js` zu finden. Neue Werkstatt-Texte werden über die Ressourcen in `config/locales/` bereitgestellt.
- `config/workshops.js` definiert Land, Schulstufen, Lehrplanversion, Referenzen, Zahlenräume, Standarddarstellungen, Bündelungsoptionen und Aufgaben. Die Schulstufe setzt den Startwert. Der Zugriff auf alte Grundlagen bleibt offen.
- `competencyGraph` verknüpft stabile IDs über gerichtete Beziehungstypen. Der Validator weist unbekannte Ziele, ungültige Beziehungstypen und Zyklen in Voraussetzungen zurück. Verwandte Kompetenzen können wechselseitig verlinkt werden. Der Graph macht freiwillige Angebote möglich.
- `observationRules` definiert die versionierten Schwellenwerte und Speichergrenzen. Aufgaben und Ereignisformate mit historischen IDs nur mit einer Migrationsregel ändern. Änderungen an Quellen oder Lernzielen benötigen fachliches Review und eine neue dokumentierte Fassung.

## Aktuelle Grenzen

Die Werkstatt konzentriert sich auf Mengen, Zerlegung, Bündeln, Entbündeln und Stellenwerte bis 1.000. Vergleich, Vorgänger und Nachfolger, weiterführende Rechenoperationen, Geometrie, Maße, statistische Darstellungen und die großen Zahlenräume sind künftige Inhaltsarbeit. Die wiederverwendbaren Elemente sind der Modus- und Ereignisablauf, der Graph, die Hilfeschnittstelle sowie das Trennen von Aktion und Fachprüfung. Eine zweite fachliche Werkstatt und ein vollständiger allgemeiner Mechanik-Katalog stehen aus. Automatische Migration inkompatibler historischer Konfigurationen und atomare Schreibvorgänge über mehrere Tabs hinweg sind offene Arbeitspakete.
