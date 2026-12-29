# Weitere Fächer: Lehrplanabgleich Volksschule

Arbeitsstand 27. Dezember 2026. Abgleich des Flutter-Arbeitsbaums, nicht des separaten Browser-Prototyps. Maßgebliche Primärquelle ist der [RIS-Lehrplan der Volksschule, Anlage 1](https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Anlage=1&Artikel=&Gesetzesnummer=10009275&Paragraf=&Uebergangsrecht=). Die Tabelle bündelt die stufenspezifischen Anforderungen aus Teil 9. [Geltungsstand und Grenzen](lehrplan-abgleich.md)

## Befund im Produkt

Die Fachmodelle [curriculum.dart](../lib/model/curriculum.dart) und [workshop_task.dart](../lib/model/workshop_task.dart) führen ausschließlich Mathematik und Deutsch. Ein Themenlabel ist noch keine Übung: [app_de_AT.arb](../lib/l10n/app_de_AT.arb) enthält „Musik & Tanz“ und „Kunst & Basteln“ (Zeilen 555, 558). Die Bewegungs-Pausenspiele derselben Datei (Zeilen 1197, 1228–1239) bieten körperliche Impulse und einfache Rhythmen; sie belegen weder ein Sportcurriculum noch eine Kompetenzmessung. Die Tabelle bewertet ausschließlich diese im Code gefundenen Belege; fehlender Nachweis bedeutet nicht, dass die App keinerlei thematische Erwähnung enthält.

## Noch offene Kompetenzbereiche

Jede Zeile bezeichnet einen fehlenden systematischen Lernweg über vier Schulstufen. Einzelne Berührungspunkte sind unter der Tabelle ausgewiesen. Die Beispiele verdichten die Anforderungen und zeigen, woran die Fachleistung erkennbar wäre.

| Fach und Bereich | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| Fremdsprache · Hören | Vertraute Wörter und Aufträge mit Hilfen verstehen | Informationen aus kurzen Hörtexten entnehmen | Aussagen und Fragen im Kontext verstehen | Details einfacher Hörtexte erschließen |
| Sprechen | Laute und Wendungen nachsprechen, reagieren | Über Vertrautes sprechen und Fragen stellen | Verständlich berichten und Dialoge führen | Alltagssituationen im Austausch bewältigen |
| Lesen | Bekannte Wortbilder mitlesen | Wendungen wiedererkennen und verstehen | Kurze Dialoge und Sachtexte lesen | Sätze und einfache Texte erschließen |
| Schreiben | Erste bekannte Wörter nach Vorlage | Phrasen nach Vorlage, Schriftbilder vergleichen | Kurze Texte ergänzen | Einfache Sätze nach Muster und kurze Texte gestalten |
| Musik · Singen und Musizieren | Stimme, Körperklänge, Instrumente, grafische Zeichen | Atem, Ausdruck, Klanggeschichten und Notation | Improvisieren, mehrstimmig beginnen, dirigieren | Mehrstimmig singen, begleiten, Verläufe festhalten |
| Tanzen, Bewegen und Darstellen | Gesten, Kreistänze, Spielszenen | Gemeinsam im Takt tanzen | Tänze verschiedener Kulturen gestalten | Tanzanleitungen umsetzen und Szenen entwickeln |
| Hören und Erfassen | Klänge orten, Stille erleben, Instrumente erkennen | Kontraste beschreiben, aufeinander hören | Rolle von Stimme und Instrumenten erklären | Wirkung von Musik und Konzertbesuch reflektieren |
| Kunst und Gestaltung · Bildnerische Praxis | Ideen mit Material und einfachen Techniken ausdrücken | Gemeinsame Einfälle passend zum Inhalt gestalten | Ausdrucksmittel, Schrift und Bildzeichen erproben | Eigenes Bildprojekt planen und durchführen |
| Wahrnehmen und Reflektieren | Eigene und fremde Arbeiten betrachten | Alltagsgestaltung und Kunst vergleichen | Gestaltung und Wirkung untersuchen | Eigene und fremde Entscheidungen reflektieren |
| Kommunizieren | Werkzeuge und Material benennen | Über Verfahren und Bilder sprechen | Bildideen und Fachbegriffe erläutern | Arbeiten präsentieren und begründet besprechen |
| Technik und Design · Entwickeln | Feinmotorik, Fasern, Holz und Papier erkunden | Textile Flächen und Ton einbeziehen | Weitere Werkstoffe und Verfahren vergleichen, planen | Allein und gemeinsam entwerfen |
| Herstellen | Werkstücke anfertigen, Werkzeuge sicher nutzen | Verfahren verbinden und Material bewusst einsetzen | Material und Werkzeug auswählen, Arbeitsplatz organisieren | Für den Entwurf passend verarbeiten, Sicherheit einhalten |
| Reflektieren | Werkstück vorstellen | Verfahren fachsprachlich erklären | Ergebnis prüfen und Schlüsse formulieren | Verbesserungen ableiten und auf Alltag übertragen |
| Sport · Fachkompetenz | Koordination, Spiel, Turnen, Laufen, Springen, Werfen, Bewegung im Freien | Spiele und Geräte variieren, Ausdruck, achtsames Kräftemessen | Ballspiele, Turnen, Leichtathletik, Tanz, Wasser, Rollen und Gleiten | Komplexere Spiele, Akrobatik, Schwimmen, Tauchen, weiteres Roll- oder Gleitgerät |
| Methodenkompetenz | Ordnung, Sicherheit und Aufträge verstehen | Gesundheitsverhalten und Sportwissen anwenden | Risiken erkennen, helfen und sichern | Selbstständig üben, durchhalten und Rückmeldung nutzen |
| Sozialkompetenz | In der Gruppe kooperieren | Unterschiedliche Fähigkeiten respektieren | Verantwortung übernehmen, Ergebnisse beobachten | Fairness beurteilen und umsetzen |
| Selbstkompetenz | Körper und Bewegungen wahrnehmen | Emotionen bei Sieg und Niederlage regulieren | Eigene Grenzen und Stärken einschätzen | Körperreaktionen bei Anstrengung und Erholung deuten |

## Was sich weiterverwenden lässt

- **Sprache** – Vorlesefunktion, türkische Tipps und übersetzte Bedienung erleichtern den Einstieg. Für Fremdsprachen braucht es eigens ausgewählte Hörtexte, Sprechanlässe und aufeinander aufbauende Lese- und Schreibaufgaben. In Stufe 1 und 2 ist die lebende Fremdsprache eine verbindliche Übung, danach ein Pflichtgegenstand.
- **Musik und Sport** – Klatsch- und Bewegungspausen lassen sich um gezielte Rhythmus- oder Wahrnehmungsaufträge ergänzen. Gemeinsames Singen, Bewegungssicherheit und tatsächliche Schwimmfertigkeit brauchen Beobachtung vor Ort.
- **Kunst und Technik** – D1.05 lässt zeichnen, M1.10 und M4.08 regen Falten und räumliches Arbeiten an. Für eine fachliche Bewertung fehlen etwa die begründete Materialwahl, die Prüfung des Werkstücks und ein Gespräch über Bildwirkung.
