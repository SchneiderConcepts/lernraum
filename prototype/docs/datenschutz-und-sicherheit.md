# Datenschutz und Sicherheit

## Lokale Daten

Profile tragen einen frei gewählten Namen und eine Schulstufe. Für den Prototyp Fantasienamen verwenden. Die Werkstatt benötigt weder Geburtsdatum, Geschlecht, medizinische Angaben noch ein Konto. Werkstattzustände und operative Beobachtungen verbleiben im Browser. Der Service-Worker-Cache speichert Programmdateien. Forschungsdatenerhebung und personenbezogene Telemetrie sind deaktiviert.

Die App übernimmt das lokale Speichermodell des Prototyps. Im Browserprofil gespeicherte Daten stehen anderen Personen mit Zugriff auf dasselbe Browserprofil oder auf Gerätebackups unter Umständen zur Verfügung. Die Anwendungsprofile ersetzen keine Benutzerkonten. Einzelne Profile lassen sich über die Löschfunktion entfernen. Wer alle App-Daten verwerfen möchte, löscht die Website-Daten des Origins im Browser. Andere geöffnete Tabs übernehmen Änderungen am lokalen Speicher. Der Speicheradapter weist Schreibversuche auf Basis eines erkennbar veralteten Stands ab. Exakt gleichzeitige Änderungen mehrerer Tabs sind mit diesem Browser-Speicher nicht atomar. Geräteübergreifende Synchronisation und Verschlüsselung des anwendungsinternen Speichers sind offen. Erkenntnisse aus lokalem Fortschritt sollen weder veröffentlicht noch automatisch exportiert werden.

## Vertrauensgrenzen

Aufgaben, Lösungsprüfung und Kompetenzgraph kommen aus der Projektkonfiguration. Eingaben an den Lernbegleiter sind begrenzte fachliche Anfragen. Ausgaben passieren eine Validierung und erhalten keine Berechtigungen für Dateien, Lernprofile, Bewertung, Werkzeuge oder Konfigurationsänderungen. In der ausgelieferten Variante stehen lokale Hilfestellungen bereit. Eine externe Anbindung setzt eine gesonderte Prüfung von Datenfluss, Sicherheit und projektspezifisch vorausgesetzter Zero Data Retention voraus.

Für App-Auslieferung außerhalb localhost sind HTTPS, geeignete Sicherheitsheader und eine Freigabe der Verteilungsform vorzusehen. Ein kompromittiertes Gerät, eine fremde Browser-Erweiterung mit Zugriff oder schädliche Programmdateien vom gleichen Origin können die lokalen Schutzgrenzen überschreiten. Die spätere Hosting-Entscheidung muss insbesondere Header, Isolation des Origins und ein überprüfbares Updateverfahren abdecken. Die [offenen Rechts- und Lizenzentscheidungen](fachquellen-und-rechtspruefung.md) gehören zur Freigabe.
