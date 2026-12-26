# Testbericht Lernraum Alpha 0.1

Stand 12. Dezember 2026. Sol prüfte den Basisstand der Mathematik-Alpha für die 1. und 2. Schulstufe. Die Nachprüfung dokumentiert den erweiterten Stand auf `main`. Die automatisierten Chromium-Läufe fanden auf lokalen Testservern mit isolierten Browserkontexten und ausschließlich Testprofilen mit Fantasienamen statt. Beim Basisstand wurde auch der dokumentierte Start mit dem Python-Server auf Port 8000 separat per HTTP geprüft.

## Nachprüfung des erweiterten Stands

| Bereich | Geprüftes Ergebnis |
| --- | --- |
| 40 Aufgaben in acht Runden | In jeder Schulstufe alle 20 Aufgaben in vier Runden zu je fünf Aufgaben durchgespielt. IDs, Eindeutigkeit der Rechenausdrücke, Zahlenräume, Lösungen und Tipps geprüft. Der Fortschritt wurde pro Runde von „Aufgabe 1 von 5“ bis „Aufgabe 5 von 5“ angezeigt. Nach Runde vier begann die Wiederholung erst über „Noch einmal üben“. |
| Fortsetzen und bestehende Profile | Nach Neuladen eine offene, eine bereits gelöste Aufgabe und einen Rundenabschluss wieder geöffnet. Mit einem Testprofil aus dem Basisstand geprüft, dass der Abschluss der damaligen ersten Runde und frühere Versuche erhalten blieben. „Neue Runde“ führte dort zur ersten neuen Aufgabe. |
| Überarbeitete Bildhilfe | Bei allen 40 Aufgaben die dargestellte Anfangsmenge sowie die hinzugefügte oder weggenommene Menge geprüft. In der 2. Schulstufe hat jeder Zehnerstreifen zehn Felder. Die Anleitung führt zuerst durch die Zehner und ergänzt bei Bedarf das Weiterzählen in Einern. Bei Minusaufgaben sind die weggenommenen Streifen oder Felder durchgestrichen und werden beim Zählen übersprungen. |
| Eingabe | Bei 320 CSS-Pixeln alle Rechenzeilen ohne horizontales Scrollen geprüft. Der Fokus lag zu Beginn jeder Aufgabe im Antwortfeld. In der vorherigen Nachprüfung wurden auch der Fokus nach einer falschen Antwort und der Pause sowie die deaktivierten Eingabevorschläge in den Formularattributen geprüft. Vorschlagsleisten einer echten Bildschirmtastatur waren dabei nicht Teil des Tests. |
| Nutzung von Bildhilfe und Tipp | Die Begleitpersonenansicht zeigt die getrennte Anzahl pro Hilfeart und den Status je Aufgabe. Mehrfaches Öffnen und erneutes Bearbeiten derselben Aufgabe erhöhten die Anzahl nicht. Ein gültiger Antwortversuch nach Öffnen setzte den jeweiligen Status auch bei einer falschen Antwort. Geprüft wurden außerdem eine ungültige Eingabe, Öffnen erst nach der richtigen Lösung sowie Neuladen zwischen Hilfe und Versuch. |
| Vertauschte Ziffern | Die Übersicht zählt genau umgedrehte Ziffern bei zweistelligen Lösungen, etwa `25` bei `52`. Geprüft wurden wiederholte Eingaben, `05` bei `50` und die Abgrenzung gegenüber `5` bei `50`, anderen falschen Antworten, richtigen Antworten und einer dreistelligen Lösung. Für dieses Merkmal wird eine Markierung am Versuch gespeichert. Die neue Zählung erfasst ausschließlich Versuche ab dieser Version. |
| Lokale Daten | Die neuen Aktivitätsdaten blieben nach Neuladen erhalten, waren je Profil getrennt und wurden beim endgültigen Löschen eines Profils mit entfernt. In den beiden Nachprüfungen waren alle beobachteten Anfragen lokal. Es traten keine unbehandelten JavaScript-Ausnahmen auf. |

## Lernabläufe und lokale Daten am Basisstand

| Bereich | Ergebnis |
| --- | --- |
| Beide Runden | Vom Anlegen je eines Profils bis zum Abschluss alle fünf Aufgaben pro Schulstufe in der vorgesehenen Reihenfolge bearbeitet. Bei jeder der zehn Aufgaben zuerst eine falsche und dann eine richtige Antwort geprüft. Nach der falschen Antwort blieb dieselbe Aufgabe offen. Nach der richtigen Antwort blieb die Lösung sichtbar, bis der nächste Schritt gewählt wurde. Nach Aufgabe fünf erschien der Abschluss. Dort waren „Zum Start“ und „Neue Runde“ sichtbar. Der ausdrückliche Neustart wurde geprüft. |
| Bildhilfe, Tipp und Pause | Zu allen zehn Aufgaben Bildhilfe und Tipp geöffnet und geschlossen. Die Eingabe blieb erhalten. „Pause machen“ und die Rückkehr zur selben Aufgabe mit ungeprüfter Eingabe wurden geprüft. |
| Fortsetzen | Nach Neuladen eine offene Aufgabe, eine bereits richtig gelöste Aufgabe und den Rundenabschluss wieder geöffnet. Ungeprüfte Eingaben waren nach dem Neuladen verworfen. Die bereits richtig gelöste Aufgabe zeigte die Lösung und ließ sich ohne zusätzlichen Versuch fortsetzen. |
| Profilwechsel und Begleitpersonen | Zwischen den Testprofilen gewechselt und ihren getrennten Rundenstand geprüft. In der Begleitpersonenansicht für jedes gewählte Profil 10 geprüfte und 5 richtige Antworten bestätigt. |
| Bestehende Profile | Mit simulierten Altdaten für alle vier Schulstufen geprüft, dass frühere Versuche erhalten bleiben. Für die 1. und 2. Schulstufe begann eine frische Alpha-Runde. Bei Auswahl der 3. und 4. Schulstufe erschien der Hinweis zur fehlenden Runde. Beide Profile ließen sich endgültig löschen. |
| Löschen und Speicherfehler | Die Löschung eines aktiven Alpha-Testprofils zuerst abgebrochen und danach über die Oberfläche bestätigt. Profil, Rundenstand und Versuche waren auch nach Neuladen aus dem lokalen Speicher entfernt. Das andere Profil blieb erhalten. Bei einem simulierten Schreibfehler wegen ausgeschöpfter Speicherquote erschien eine verständliche Meldung. |

## Aufgabenkatalog, Bedienung und Technik am Basisstand

| Bereich | Ergebnis |
| --- | --- |
| Aufgabenkatalog | Alle zehn Aufgaben auf eindeutige IDs, Reihenfolge, Operanden, Zahlenräume und erwartete Ergebnisse geprüft. Aufgabentext, Tipp und Bildhilfe stimmten mit der Rechenart überein. Bei Minusaufgaben waren die weggenommenen Punkte, Zehner oder Einer markiert. Der Katalog bleibt ein Entwurf. |
| Tastatur und Rückmeldung | Eine vollständige Runde der 2. Schulstufe bei 320 × 568 CSS-Pixeln mit Tastatur bedient, einschließlich Profilanlage, Hilfe, Pause und Abschluss. Der Fokus war auf den geprüften Bedienelementen sichtbar. Leere Eingaben, Dezimalzahlen und Buchstaben wurden abgewiesen und zählten nicht als Versuch. Die Rückmeldung auf eine falsche Antwort war als höfliche Statusmeldung im Zugänglichkeitsbaum vorhanden. Für alle zehn Bildhilfen waren dort Bildrolle und beschreibender Name vorhanden. |
| Smartphone und Tablet | Bei 320 × 568 CSS-Pixeln blieben alle fünf Rechenausdrücke der 2. Schulstufe einzeilig und passten ohne horizontales Scrollen in die Lernansicht. Bei 768 × 1024 CSS-Pixeln standen Aufgabe und Tipp untereinander. Nach der Korrektur des Profilchips gab es selbst mit einem 30 Zeichen langen Fantasienamen kein horizontales Scrollen. |
| Lokale Anfragen und Start | Im Chromium-Lauf blieben alle sechs erfassten Anfrage-URLs beim lokalen Ursprung. Es gab keine externen Anfragen und keine unbehandelten JavaScript-Ausnahmen. Beim separaten Python-Test auf Port 8000 lieferten Startseite, Stylesheet und die vier JavaScript-Module jeweils HTTP 200. |

## Vor einem Einsatz offen

1. **Fachliche Freigabe des Aufgabenkatalogs.** Fachpersonen für die österreichische Volksschule sollen alle 40 Aufgaben einschließlich Zuordnung zu den Schulstufen, Mathematik, Sprache, Tipps und Bildhilfen prüfen und den Katalog ausdrücklich freigeben.
2. **Begleitete Erprobung mit Kindern.** Mit Kindern der 1. und 2. Schulstufe beobachten, ob sie den Auftrag verstehen, Bildhilfe oder Tipp selbst finden und danach einen eigenen Rechenschritt versuchen. Die Verständlichkeit der Rückmeldungen sowie Pause und Wiedereinstieg mitbeobachten. Diese Beobachtungen stehen aus.
3. **Barrierefreiheit und Geräte.** Die Bedienung mit echten Screenreadern und auf realen Smartphones und Tablets erproben. Weitere Browser, Vergrößerungsstufen sowie Kontraste und Tastaturwege über die geprüfte Runde hinaus sind offen.
4. **Datenschutz und Betrieb.** Vor dem Umgang mit echten Kinderdaten klären, wie die lokal gespeicherten Profile und Aktivitäten auf gemeinsam genutzten Geräten geschützt und gelöscht werden. Gleichzeitige Tabs und Browserdatenlöschung wurden in diesem Durchlauf nicht geprüft.
