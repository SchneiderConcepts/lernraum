# ADR 0001 – Statische MVC-Werkstatt und lokale Regeln

Status: für den Prototyp angenommen.

## Ausgangslage

Der vorhandene Lernraum lädt ES-Module aus einem statischen Verzeichnis und speichert Profile und Übungsstände lokal. Die neue Werkstatt soll offline laufen, gespeicherte Profile weiterverwenden und von einem kleinen Team bearbeitet werden können.

## Entscheidung

Der Prototyp bleibt eine statische Browser-Anwendung. Das Modell besitzt Zahlenzustand, Operationen, Projektionen, Lernereignisse und fachliche Prüfregeln. Der Controller koordiniert Benutzereingaben und Persistenz. Die Ansicht rendert den jeweiligen Zustand und stellt native Bedienelemente bereit. Anwendungsdienste leiten Regeln nachvollziehbar aus lokalen Beobachtungen ab. Browser-APIs gehören an die äußeren Schichten. Fach- und Textkonfigurationen sind getrennt. Der numerische Stellenwert bleibt durch die mathematische Basis zehn bestimmt.

Die Werkstatt ergänzt die vorhandenen Profile um Daten mit eigenem Geltungsbereich. Ein Service Worker stellt statische Programmdateien nach einem erfolgreichen Erstaufruf offline bereit. Lokale Lernhilfen werden über eine schmale Anbietergrenze angefordert. Die Lernstandsbewertung bleibt deterministisch.

## Folgen

Das Projekt braucht zur Laufzeit keinen Paketserver, keine Konten und keinen Anbieterschlüssel. Origin und Browserprofil bestimmen den Zugriff auf gespeicherte Daten. Die Trennung mehrerer Lernprofile ist eine Anwendungsfunktion und bietet keine Geräte- oder OS-Zugriffskontrolle. Das Team muss Cache-Updates, gespeicherte Versionen und das Zusammenspiel aus statischer Auslieferung und Origin bei Änderungen testen. Die Aufnahme weiterer Werkstätten erfordert jeweils fachliche Regeln und eine eigenständige Prüfung.
