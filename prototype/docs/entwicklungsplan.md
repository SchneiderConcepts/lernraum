# Entwicklungsplan

Der private statische Prototyp hatte eine Browser-MVC-Struktur, Mathe-Übungsrunden für die 1. und 2. Schulstufe, eine Begleitpersonenansicht und Browser-Persistenz. Der aktive Branch folgte `lernraum/main`. Eine CI-Konfiguration, verbindliche Lizenz, ADRs und automatisierte Tests fehlten. Die anfängliche Basis für diese Werkstatt war Commit `77f87b4`.

1. Den eingecheckten Stand isolieren, bestehende Runden und gespeicherte Profile als Kompatibilitätsbasis verwenden und Zahlenräume gegen die österreichische Primärquelle abgleichen.
2. Zahlenzustand, Umwandlungen, Undo und Projektionen sowie einen konfigurierbaren Kompetenzgraphen und deterministische Aufgabenvalidierung entwickeln und prüfen.
3. Konfiguration, Lernmodi, lokale Beobachtungen und die Zahlenwerkstatt in die bestehende Anwendung einbinden. Bedienung mit Tastatur und ohne Drag-and-drop sowie Offline-Cache und lokale Lernhilfen vorsehen.
4. Eine freiwillige adaptive Rückkehr zu Grundlagen und erneuten Versuchen anschließen. Beobachtungen und Unsicherheiten pro Profil für Begleitpersonen aufbereiten.
5. Die lauffähige Strecke unabhängig im Browser prüfen, Grenzen und offene Entscheidungen festhalten, CI im bestehenden privaten Repository aktivieren und den Push samt CI-Lauf verifizieren.

## Roadmap nach der ersten Werkstatt

- Mathematik-Fachreview für Aufgaben, Orientierung, Übergänge, Transfer und lokale Beobachtungsregeln abschließen. Übungsvarianten und die vollständige curriculare Abdeckung für die 3. und 4. Schulstufe anschließend ausbauen.
- Über echte Screenreader, Vergrößerung, alternative Eingabegeräte und moderierte Erprobung die Bedienbarkeit bewerten. Freigabekriterien und Schutzkonzept vor einer Erprobung mit Kindern klären.
- Lokale Speicher- und Update-Strategie, Verteilungswege und rechtliche Einordnung für das spätere Produkt separat entscheiden. Bei zusätzlicher fachlicher Werkstatt prüfen, welche Mechaniken bereits wiederverwendbar sind.
- Forschungsdaten nur nach eigenständigem Datenschutz-, Ethik- und Evaluationskonzept erfassen. Nutzung externer KI und Veröffentlichung erst nach den jeweiligen dokumentierten Entscheidungen behandeln.
