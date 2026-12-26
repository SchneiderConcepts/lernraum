# Sicherheit des lokalen Lernbegleiters in 0.4

Die Tipps aus der App stehen auch offline zur Verfügung. Ein optionaler lokaler Modellprozess darf einen von fünf fest hinterlegten Lerntipps auswählen. Die App prüft Antworten und zeigt ausschließlich ihre eigenen Texte. Die Aufgabenauswahl, richtige Antworten, Lernstand, Bericht und Profilverwaltung laufen in der App.

## Freigabe und Grenzen

- Der Begleitbereich schaltet die optionale Modellanbindung für den aktuellen App-Lauf frei. Beim nächsten Start prüft eine Begleitperson die gespeicherten Werte und schaltet sie erneut ein.
- Die App verbindet sich direkt mit dem konfigurierten Port auf `127.0.0.1` und dem Pfad `/v1/chat/completions`. Sie nutzt keinen Proxy und folgt keinen Weiterleitungen. Die Begleitperson kontrolliert, welcher Prozess dort erreichbar ist. Die App kann deshalb auch nur die eigene Verbindung beschränken. Die Netzwerkeinstellungen des installierten Modellprozesses werden außerhalb der App verwaltet.
- Gespeichert werden Modellname, Port, Grenzwerte und Regelversion. Ein optionaler Schlüssel bleibt im Arbeitsspeicher. Er wird ausschließlich als Autorisierungsheader an den freigegebenen lokalen Endpunkt geschickt.
- Die Anfrage enthält einen festen Systemtext, ein Aufgabenbereichskürzel und technische Modellparameter. Profilnamen, Lernhistorie, ganze Aufgaben, Spracheingaben und die freie Geschichte gehören nicht zum Modellkontext. Die Geschichte bleibt im Eingabefeld, dessen Inhalt beim Verlassen verschwindet. Das Feld begrenzt die Länge auf 600 Zeichen und deaktiviert die Personalisierung der Bildschirmtastatur, soweit die Plattform dies unterstützt.
- „Mit wem kann ich sprechen?“ ist eine freiwillig aufrufbare Hilfe. Sie verweist auf eine vertraute erwachsene Person und erklärt den Umgang mit privaten Daten. Die App bewertet keine Äußerung und erstellt keine Diagnose.

## Prüfung und Ausfall

`CompanionApi.policyVersion` bezeichnet Systemtext, zugelassene Ausgabewerte, Netzwerkregeln und Budgetverfahren. Eine Änderung dieser Regeln erhöht die Version. Bei alten Einstellungen sowie nach einem App-Neustart ist eine neue Freigabe erforderlich. Änderungen an einer aktiven Konfiguration verwerfen ihre Freigabe und schließen die laufende Verbindung. Eine rückwirkende Kennzeichnung von extern installierten Modellversionen erfolgt nicht. Nach einem Modellwechsel prüft die Begleitperson den aktualisierten Modellnamen und die Konfiguration vor dem Einschalten.

Vor einer Anfrage reserviert die App dauerhaft 528 Token, davon höchstens 16 Ausgabe-Token. Sie prüft die Tagesgrenzen für Anfragen, Token und die aus dem eingegebenen Preis errechneten Kosten. Die Beträge sind Schätzungen. Ein ausbleibender oder ungültiger Modellvorschlag verbraucht die Reservierung ebenfalls. Beschädigte Budgetdaten sperren Modellanfragen.

Die App erwartet eine JSON-Antwort mit höchstens 8 KiB und genau einer Antwortoption. Erlaubt sind die fünf exakten Strategie-IDs. Antworten mit Werkzeugaufrufen oder anderen Texten werden verworfen. Bei Netzfehlern, Weiterleitungen, Fristüberschreitungen, ungültigem JSON und erschöpftem Budget bleibt der bereits angezeigte Tipp aus der App verfügbar.

## Automatisierte Prüfung

`test/companion_api_test.dart` prüft die Schnittstelle mit synthetischen lokalen HTTP-Antworten. Die Fälle umfassen Anfragefelder und vertrauliche Daten, fehlerhafte und unerwartete Antworten, Antwortgröße, Weiterleitungen, gespeicherte Einstellungen, Budget und Ausfall. Es werden keine echten Kinderdaten und keine externen Modelle verwendet. `test/learning_world_test.dart` prüft lokal getrennte Entdeckungen, die Validierung persönlicher Einstellungen und das Lesen älterer Übertragungen.
