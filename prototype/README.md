# Lernraum – Prototyp

Ein lokaler, experimenteller Prototyp für Mathematik und Deutsch in der österreichischen Volksschule. Für die 1. und 2. Schulstufe gibt es jeweils 20 Mathematikaufgaben mit Bildhilfen und Tipps in vier Fünfer-Runden. Unter „Deutsch lesen“ gibt es pro Schulstufe vier Leserunden mit je drei Texten, Verständnisfragen und Tipps. Der Aufgabenkatalog ist ein Entwurf, kein freigegebenes Lernprodukt. Eine fachliche und pädagogische Freigabe sowie begleitete Erprobungen mit Kindern stehen getrennt voneinander noch aus und müssen vor einem Einsatz erfolgen.

## Lokal starten

In diesem Projektverzeichnis `python3 -m http.server 8000 --bind 127.0.0.1` ausführen und [http://127.0.0.1:8000](http://127.0.0.1:8000) öffnen. Ein aktueller Browser und JavaScript sind erforderlich. Es sind keine Pakete oder externen Dienste nötig; die Anwendung stellt keine externen Anfragen.

## Zahlenwerkstatt

Lege ein lokales Profil für die 1. bis 4. Schulstufe an, wähle es aus und öffne **Zahlenwerkstatt**. Im freien Entdecken kannst du Einer hinzufügen und entfernen, Zehner und Hunderter bündeln oder wieder öffnen. Mit **Rückgängig** lässt sich ein Werkstattschritt zurücknehmen. Du kannst zwischen Schachteln, Mengenfeld, Zahlenstrahl, Stellenwerttafel und Zahlendarstellung wechseln. Die Modi für angeleitetes Entdecken, Üben und Überprüfen ergänzen das freie Experimentieren. Unter **Für Begleitpersonen** sind die lokalen Werkstattbeobachtungen einsehbar.

Die Startauswahl richtet sich nach der Schulstufe. Alle Zahlenräume bis 10, 20, 100 und 1.000 bleiben wählbar. Für die 4. Schulstufe ist die Werkstatt ein Wiederholungsangebot. Nach einem vollständigen Erstaufruf mit aktivem Service Worker kannst du dieselbe Browser-Adresse auch offline erneut öffnen. Die Lernhilfen sind lokal verfügbar.

## Sprachwerkstatt

Wähle auf der Startseite **Deutsch · Sprachwerkstatt**. Dort kannst du ab der 1. Schulstufe Wörter aus Buchstaben und Silben bauen, Wörter in Silben zerlegen, Sätze legen und Arbeitsaufträge ordnen. Die Lehrplanstufe bestimmt das Einstiegsangebot. Du kannst Aufgaben jeder Stufe auswählen.

In der Zahlenwerkstatt führt im Zahlenraum bis 20 die Zerlegungsaufgabe mit den Murmeln zu einem freiwilligen Sprachtraining. Du kannst die Handlungsschritte ordnen und danach zur Rechenaufgabe zurückkehren. Die Begleitpersonenansicht zeigt die Lernbeobachtungen beider Fächer getrennt. Profilfortschritt und Hilfen bleiben nach dem ersten vollständigen Laden offline verfügbar.

## Bestehende Mathe-Runden und lokale Daten

Nur Fantasienamen und Beispieldaten verwenden. Ein Profil für die 1. oder 2. Schulstufe anlegen, optional eine Interessenwelt auswählen und die Runde bearbeiten. Die gewählte Welt bestimmt die kurzen Rechengeschichten zu Plus und Minus. Ohne Themenwahl erscheinen neutrale Anweisungen. „Mathe weiterlernen“ und „Deutsch lesen“ nehmen den gespeicherten Fortschritt des jeweiligen Fachs wieder auf, auch nach einem Neuladen oder Profilwechsel. Mit „Neue Runde“ geht es zur nächsten Runde mit fünf Matheaufgaben oder drei Lesetexten. Nach der vierten Runde führt „Noch einmal üben“ zurück zur ersten Runde. Profile der 3. und 4. Schulstufe können die Zahlenwerkstatt und die Sprachwerkstatt öffnen. Frühere Aktivitäten bleiben erhalten. Die Ansicht für Begleitpersonen zeigt lokale Aktivitätszahlen. Sie erfasst je Profil und Aufgabe einmal, ob Bildhilfe oder Tipp geöffnet wurde und ob in derselben Bearbeitung ein gültiger Antwortversuch danach folgte. Bei zweistelligen Lösungen wird außerdem gezählt, wie oft genau die beiden Lösungsziffern in umgekehrter Reihenfolge eingegeben wurden. Für diese zusätzlichen Angaben beginnt die Zählung mit der neuen Version.

Profile, Antworten und Rundenstände liegen unter dem bestehenden Schlüssel `learning-prototype-v1` im localStorage des jeweiligen Browsers. Einzelne Profile mit ihren Daten können auf der Startseite gelöscht werden; alle Daten können über die Website-Daten des Browsers entfernt werden. Der Speicher ist unverschlüsselt, nicht zwischen Geräten synchronisiert und für andere Personen mit Zugriff auf das Browserprofil zugänglich. Eine noch nicht eingereichte Eingabe bleibt während der Sitzung erhalten, etwa bei einer Pause; sie wird nicht bei jeder Eingabe gespeichert. Bei Speicherfehlern erscheint ein Hinweis.

## Redaktioneller Ablauf für Mathematik

Die Aufgaben und ihre Bildhilfen sind in `config/content.js` vorgegeben. Erwachsene können die folgenden Angaben zu vorgegebenen Beispielen manuell an Gemini geben, ohne personenbezogene Daten zu übermitteln. Die Anwendung selbst enthält keine Gemini-Anbindung, keinen API-Schlüssel und keinen Chat. Ausgabe fachlich und sprachlich prüfen, insbesondere Rechenart und Operanden, ob der Tipp das Ergebnis offenlässt, und ob Text und Bildhilfe übereinstimmen. Erst nach Prüfung und Freigabe geeignete Texte manuell in die Konfiguration übernehmen; generierte Texte werden nicht automatisch übernommen.

> Erstelle für die folgenden vorgegebenen Rechenaufgaben kurze Texte für Kinder der angegebenen Schulstufe einer österreichischen Volksschule. Gib pro Aufgabe die Aufgaben-ID, einen kurzen Aufgabentext und einen Tipp mit höchstens zwei kurzen Sätzen aus. Der Tipp soll genau einen nächsten Rechenschritt anstoßen und das Ergebnis offenlassen. Behalte Operanden und Rechenart bei. Beziehe dich nur auf die angegebene Bildhilfe. Verwende keine Namen oder sonstigen personenbezogenen Daten. Aufgaben: [Aufgaben-ID, Schulstufe, Rechenausdruck, Bildhilfe].

## Struktur und Grenzen

- `config/content.js`: Mathematikaufgaben und Themenwelten.
- `config/reading.js`: Texte und Verständnisfragen für die Leserunden.
- `src/model`: lokaler Zustand und Aufgabenmodell.
- `src/view`: Darstellung.
- `src/controller`: Ereignisse und Abläufe.
- `styles.css`: responsives Erscheinungsbild.

Der Aufgabenkatalog und die Kompetenzregeln sind vorläufig. Fachliche Freigabe und Erprobung sind offen. Es gelten die [Lizenzen und die Zusatzerlaubnis von Lernraum](../LICENSE.md). Der Prototyp verarbeitet Profile lokal und bietet keine medizinische Diagnostik.

## Projektdokumentation

- [Abschlussbericht zur Sprachwerkstatt](docs/abschlussbericht-sprachwerkstatt.md)
- [Fachquellen der Sprachwerkstatt](docs/fachquellen-sprachwerkstatt.md)
- [Abschlussbericht zur Zahlenwerkstatt](docs/abschlussbericht-zahlenwerkstatt.md)
- [Werkstatt, Modell und Konfiguration](docs/werkstatt-und-kompetenzmodell.md)
- [Architekturentscheidung](docs/adr/0001-statische-mvc-werkstatt.md)
- [Entwicklungsplan und Roadmap](docs/entwicklungsplan.md)
- [Entwicklung, Tests und CI](docs/entwicklung-und-qualitaet.md)
- [Datenschutz und Sicherheit](docs/datenschutz-und-sicherheit.md)
- [Fachquellen, Accessibility und Rechtsfragen](docs/fachquellen-und-rechtspruefung.md)
