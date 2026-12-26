# Barrierefreiheit prüfen

Stand 18. Dezember 2026 · Lernraum 0.8.0+12 · technische Erprobung

Neu sind [Hörwege und schrittweise Aufträge](audio-offline.md). Eine Linux-Probe mit isolierter Sitzung prüfte den automatischen Start und seine Unterdrückung beim gesetzten AT-SPI-Merkmal für Bildschirmlesehilfen. Das Hören selbst wurde dabei durch eine WAV-Aufzeichnung ersetzt. Die Uhr beschreibt die Positionen der Zeiger, ohne die gesuchte Uhrzeit anzusagen. Die neuen Bildhilfen zu Sachaufgaben wiederholen die vorgelesenen Angaben. Die Tests für die Mathematikbeispiele umfassen eine schmale Fläche bei doppelter Schriftgröße. Die vollständige Bedienprüfung aller Seiten und Plattformen bleibt offen.

## Maßstab

Das technische Projektziel sind die anwendbaren Anforderungen der Stufen A und AA der [WCAG 2.2](https://www.w3.org/TR/WCAG22/). Für die native App dient [WCAG2ICT](https://www.w3.org/TR/wcag2ict-22/) als Auslegungshilfe. Die [EN 301 549 V4.1.1, September 2026](https://www.etsi.org/deliver/etsi_en/301500_301599/301549/04.01.01_60/en_301549v040101p.pdf) ergänzt die Prüfung, insbesondere mit Abschnitt 11 für Software, der Zusammenarbeit mit Hilfstechnologien und dem Umgang mit Benutzereinstellungen. Die allgemeinen Anforderungen, funktionalen Leistungsanforderungen, Dokumentation und Unterstützung sind ebenfalls auf Anwendbarkeit zu prüfen. Für Aufmerksamkeit, Sprache und Arbeitsgedächtnis orientiert sich die Gestaltung zusätzlich an der [W3C-Hilfe zu kognitiver Zugänglichkeit](https://www.w3.org/TR/coga-usable/).

Die folgende Auswahl ist ein Arbeitsplan. Es gibt noch keine vollständige Einzelbewertung aller anwendbaren Kriterien und keine Konformitätserklärung. Für einen konkreten Einsatz sind anwendbare Normfassung und Rechtsgrundlage separat festzustellen. In Österreich zählt [§ 2 BaFG](https://www.ris.bka.gv.at/Dokumente/Bundesnormen/NOR40254362/NOR40254362.pdf) die erfassten Produkte und Dienstleistungen auf. Das [WZG](https://ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20010727) hat einen eigenen Anwendungsbereich für Websites und mobile Anwendungen des Bundes und bestimmter Einrichtungen. Trägerschaft, Landesrecht, Beschaffung und Vertriebsweg sind mit der jeweiligen Einrichtung zu klären.

## Prüfmatrix für die App

| Bereich und WCAG-Auswahl | Umgesetzt oder automatisiert geprüft | Noch zu prüfen |
| --- | --- | --- |
| Bilder und Struktur · 1.1.1, 1.3.1–3 | Beschreibungen für Lernmaterial, Angaben zu geometrischen Figuren, Textansichten, Positionsangaben in Punktmustern, Überschriften und Statusmeldungen | Blinde Lernende lösen Aufgaben mit vergleichbarer Informationsmenge. Prüfen, ob eine Beschreibung die gesuchte Lösung verrät oder eine relevante Eigenschaft weglässt. Reihenfolge mit Braille und Screenreader prüfen. |
| Hören und Stimme · 1.2, 1.4.2 | Vorgelesene Aufgaben sind als Text verfügbar. Start, Stopp, Tempo und Meldungen zur Verfügbarkeit der Stimme. Kein Mikrofon für die Übungen. | Offline auf jedem System mit und ohne installierte Stimme testen. Hörübungen unterscheiden sich fachlich von Leseübungen. Gleichwertige Lernwege mit gehörlosen und schwerhörigen Menschen entwickeln. Bei künftigen Medien Untertitel, Transkripte und Audiodeskription vor der Freigabe prüfen. ÖGS als eigene Sprache planen. |
| Farbe und Kontrast · 1.4.1, 1.4.3, 1.4.11 | Häkchen bei Auswahl, hohe Kontraste in beiden Designs, verstärkte Konturen am Dienes-Material, Flutter-Textkontrasttests auf ausgewählten Seiten | Normalen Text mit mindestens 4,5 zu 1 und großen Text mit 3 zu 1 prüfen. Erforderliche Komponenten und grafische Informationen mit 3 zu 1 prüfen. Zustände, eigene Zeichnungen und Systemfarben einzeln messen. |
| Schrift und Platz · 1.3.4, 1.4.4, 1.4.10, 1.4.12 | Schrift, Buchstaben- und Zeilenabstand je Profil. Systemskalierung bleibt erhalten. Schmaler Bildschirm, 200 Prozent Schrift und Bericht in umgekehrter Schreibrichtung als Testfälle | Alle Dialoge bei 320 logischen Pixeln, maximalen kombinierten Abständen, Querformat, Bildschirmtastatur, Vergrößerung und langen Übersetzungen durchspielen. Text, Fokus und Aktionen bleiben erreichbar. |
| Eingabe und Fokus · 2.1.1–2, 2.4.3, 2.4.7, 2.4.11, 2.5.3, 2.5.7–8 | Tabulator und Aktivierung am Profilformular, Fokusrahmen für Schaltflächen, beschriftete Aktionen, alternative Schaltflächen zum Ziehen und Sortieren. Flutter prüft auf ausgewählten Seiten Android-Tippziele von 48 × 48 logischen Pixeln. | Durchgehende Bedienung ohne Zeigegerät, Rückkehr aus Dialogen, Fokus nach Fehlern und beim Scrollen. Schaltersteuerung, Sprachsteuerung, Abbruch von Gesten und alle Zielgrößen auf Geräten prüfen. Das Flutter-Prüfmaß ist ein eigenes Testkriterium. |
| Zeit, Bewegung und Aufmerksamkeit · 2.2.1–2, 2.3.1 | Pausen ohne Leistungsverlust, freiwilliges Verdecken der Punktemuster, abschaltbare Erfolgssymbole, reduzierte Routen- und Aufklappanimationen | Sicherheitsbedingte Sperre des Erwachsenenbereichs auf Vorwarnung, Ausnahmen und Wiederaufnahme prüfen. Alle Übergänge, Animationen und Reizbelastung mit Kindern erproben. |
| Sprache und Verständlichkeit · 3.1.1–2, 3.2, 3.3 | Getrennte Sprachwahl, lokalisierte Beschriftungen, Sprachattribute an Aufgaben und Tipps, deutsche Ersatzhinweise mit deutscher Kennung. Sichtbare Fehlerrückmeldung. | Gemischte Passagen, eingebettete deutsche Wörter, Sprechweise von Zahlen und Einheiten sowie das Vorlesen der Ersatztexte mit echten Stimmen prüfen. Eingabe- und Wiederherstellungsfehler mit Hilfsmitteln beheben können. |
| Zugang und Status · 3.3.8, 4.1.2–3 | Semantische Bezeichnungen, Rollen, Bedienaktionen, Live-Meldungen und geschützter Berichtseinstieg. Ein Linux-Test bedient die native Schnittstelle. | Gerätefreigabe, Zugangscodes, Einfügen aus Passwortmanagern, erneutes Entsperren, Löschung und Transfer vollständig mit Hilfsmitteln prüfen. Ungewollte Ausgabe von Geheimnissen verhindern. |

Eine Bedienhilfe wie Screenreader, Vergrößerung oder alternative Eingabe löst keine fachliche Hilfemeldung aus. Ein ausdrücklich geöffneter inhaltlicher Tipp oder eine zusätzliche Rechenhilfe kann als Unterstützung zählen. Beim Vorlesen von Texten können eigene Beobachtungen zum Hörverstehen entstehen. Diese Unterscheidung ist mit Fachpersonen und betroffenen Kindern zu prüfen.

## Reproduzierbare Prüfung

Im Projektverzeichnis mit dem festgelegten Flutter-SDK ausführen.

```sh
flutter pub get --enforce-lockfile
python3 tool/check_native_boundaries.py
python3 tool/generate_messages.py --check
flutter test test/accessibility_guidelines_test.dart test/accessibility_test.dart test/learning_text_test.dart test/text_display_test.dart test/profile_preferences_test.dart test/subitizing_test.dart
flutter build linux --release
/usr/bin/python3 tool/linux_atspi_smoke.py
```

Der [Linux-Test](../tool/linux_atspi_smoke.py) braucht eine grafische Sitzung oder Xvfb, D-Bus, PyGObject, die AT-SPI-Bindungen und die GTK-Brücke. Er verwendet ein temporäres Datenverzeichnis, eine eigene Bussitzung und flüchtige Einstellungen. Als einziges optionales Argument kann der Pfad zur entpackten Programmdatei angegeben werden. Ist Orca vorhanden, prüft das Skript auch dessen Anwendungsliste. Es steuert die Oberfläche direkt über AT-SPI. Das ersetzt keine Bedienung über die tatsächliche Sprach- oder Brailleausgabe.

| System | Hilfsmittel und aktueller Nachweis |
| --- | --- |
| Linux | Das entpackte AMD64-Paket lieferte die Bedienelemente über AT-SPI. Profil „Wolke“ anlegen, speichern und Mathematik öffnen gelangen. Vorlesen, Prüfen und Pause wurden gefunden. Orca erkannte das Programm. Ein zweiter Lauf mit Xvfb gelang ebenfalls. Sprachausgabe, Braille und vollständige Tastaturbedienung sind offen. |
| Android | TalkBack, Switch Access, Schrift- und Anzeigegröße, Bildschirmtastatur und Offline-Stimmen offen. |
| iOS und iPadOS | VoiceOver, Schaltersteuerung, dynamische Schrift, Vergrößerung und externe Tastatur offen. |
| Windows | Sprachausgabe, NVDA, JAWS, Kontrastdesigns und vollständige Tastaturbedienung offen. |
| macOS | VoiceOver, Schaltersteuerung, Kontrast, Zoom, Bewegungsreduktion und Tastatur offen. |

## Manueller Abnahmelauf

1. Im Flugmodus mit leerem Profil beginnen. Sprache und Anzeige vor der Profilanlage einstellen, Schuleinstufung wählen und die App neu starten.
2. Mit demselben Hilfsmittel Mathematik, Lesen, Zahlen-, Sprach- und Aufgabenwerkstatt sowie beide Lehrpläne öffnen. Je eine Aufgabe bearbeiten, einen Fehler berichtigen, eine Pause machen, eine Hilfe öffnen und zurückkehren. Bei einer offenen Aufgabe die Selbstkontrolle bedienen.
3. Eine Schachtel ohne Ziehen bündeln und öffnen, eine Reihenfolge umstellen, eine Grafik ohne Sicht und eine vorgelesene Aufgabe ohne Ton bearbeiten. Anweisungen müssen verständlich und alle Aktionen auffindbar bleiben.
4. Eine Begleitperson richtet den geschützten Bereich ein. Nach Sperre, Wiederherstellung und Testtransfer den Bericht vergleichen. Beim Wechsel von Profilen dürfen keine Einstellungen oder Entdeckungen eines anderen Kindes übernommen werden.
5. Pro Befund Version, Zielsystem, Hilfsmittel mit Version, Sprachkombination, Eingabemethode, betroffenes Kriterium, Schritte, erwartetes und tatsächliches Ergebnis sowie Nachprüfung dokumentieren. Ungeprüfte und begründet nicht anwendbare Anforderungen getrennt führen. Nur fiktive Daten in technischer Evidenz verwenden.
