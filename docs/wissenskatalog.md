# Lehrplan und Wissensstand

Der lokale Wissenskatalog enthält vorläufige Zuordnungen für die Übungen der Volksschule in Mathematik und Deutsch sowie allgemeines pädagogisches Hintergrundwissen mit Quellen. Die Zuordnungen verwenden die bestehenden Kompetenz-IDs. Inhalte, Quellen und Status werden im entsperrten Erwachsenenbereich unter **Lehrplan und Wissen** angezeigt. Die erste Revision dokumentiert eine technische Erstaufnahme. Die fachliche Freigabe und die Evaluation der App stehen aus.

## Tägliche Quellen- und Sicherheitsprüfung

Der GitHub-Workflow **Native MVP** prüft täglich um 05:37 UTC und bei manueller Ausführung die zur jeweiligen Abrufzeit gültigen RIS-Fassungen der [Anlage A](https://ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10009275&Anlage=1) und der [Inkrafttretensbestimmungen](https://ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10009275&Artikel=1&Paragraf=5). Bei der technischen Erstaufnahme verweisen sie auf [NOR40271469](https://ris.bka.gv.at/eli/bgbl/1963/134/ANL1/NOR40271469) und [NOR40271468](https://ris.bka.gv.at/eli/bgbl/1963/134/A1P5/NOR40271468).

Der Vergleich umfasst die ELI-Fassung sowie einen SHA-256-Hash des normalisierten sichtbaren Normtextes. Die Prüfung erwartet RIS-Dokumentstruktur, Inhalt und Fassung. Sie berücksichtigt Tabellenstruktur und Bildverweise über deren HTML-Einbettung. Änderungen an separat ausgelieferten Bilddateien bei gleichbleibendem Verweis erkennt die Prüfung nicht. Weitere Lehrplanquellen und künftige Fassungen vor ihrem Inkrafttreten liegen außerhalb der Überwachung.

| Status im Artefakt `curriculum-status` | Bedeutung |
| --- | --- |
| `UNCHANGED` | ELI und Texthash stimmen mit dem Vergleichsstand überein. |
| `PENDING_REVIEW` | Eine Fassung oder ihr Text hat sich geändert. |
| `SOURCE_UNAVAILABLE` | Der Abruf ist fehlgeschlagen. |
| `VALIDATION_FAILED` | Die Antwort konnte nicht als erwartetes RIS-Dokument ausgewertet werden. |
| `PIPELINE_FAILED` | Der vorbereitete Vergleichsstand oder der Prüfprozess ist fehlerhaft. |

Der Workflow markiert jede Abweichung als Fehler und speichert das Ergebnis mit Zeitstempel im Artefakt. Ein ausgebliebener Workflow hat keinen aktuellen Prüfbericht. Ein unabhängiger Wächter ist noch nicht eingerichtet. Die Ergebnisse bleiben in GitHub Actions. Die App führt keine Abrufe durch.

Die täglichen Sicherheitsprüfungen prüfen die Dart-Sperrdatei mit OSV-Scanner und den ausgecheckten Git-Stand mit Gitleaks. Die CycloneDX-Stückliste umfasst den aufgelösten Dart- und Flutter-Paketgraphen mit Entwicklungsabhängigkeiten und Toolchain-Versionen. Sie wird als `lernraum-dart-sbom` gespeichert. Das Inventar enthält keine vollständige Auflösung nativer Android-, Apple-, Windows- oder Linux-Abhängigkeiten.

## Prüf- und Freigabeablauf

1. Den Bericht mit `python3 tool/check_curriculum.py --output /tmp/lernraum-ris-status.json` abrufen und die versionierten ELI-Fassungen vergleichen. Betroffene Schulstufen, Wirksamkeitsdatum und konkrete Zuordnungen beurteilen.
2. Falls eine Änderung vorliegt, die Katalogrevision erhöhen und Katalog, Quellenmetadaten und RIS-Vergleichsstand zusammen aktualisieren. Die Fachprüfung hält ihr Datum, die verantwortliche Person, den Umfang und einen Verweis auf die nachvollziehbare Entscheidung im Freigabedatensatz fest. Diesen mit dem SHA-256 des Katalogs und den geprüften Quellenhashes binden. Bei einer dokumentierten Freigabe lautet der Status im Katalog und im Freigabedatensatz `approved`.
3. Katalog und Freigabedatensatz gemeinsam im Pull Request prüfen. Die CI kontrolliert Hashbindung, Quell-ELI und Revisionsfortschritt. Die personelle und fachliche Prüfung erfolgt im Pull Request. Die CI übernimmt keine Inhalte aus der Quelle.

## Signierte Offline-Pakete

Der reguläre Testbuild enthält Katalog und Wissensansicht. Ein Build mit `--dart-define=LERNRAUM_KNOWLEDGE_PUBLIC_KEY=<base64>` erhält zusätzlich die Importfunktion im entsperrten Erwachsenenbereich. Der Wert kodiert den öffentlichen Ed25519-Schlüssel als 32 rohe Bytes. Die Produktionsschlüssel, Freigaben zur Herausgabe und der Vertrieb der Pakete stehen aus. Ein privater Schlüssel bleibt außerhalb der App, des Repos und der CI.

Das Paket zur manuellen Eingabe besteht aus den folgenden Base64-kodierten Bytes:

1. 64 Byte rohe Ed25519-Signatur.
2. UTF-8-JSON mit den zwei Feldern `readerVersion` (aktuell `1`) und `catalog` (Katalogobjekt inklusive `schema`, aktuell `1`).

Die Signatur umfasst die UTF-8-Bytes des Präfixes `Lernraum knowledge package v1\n` mit einem abschließenden Zeilenumbruch, unmittelbar gefolgt von den unveränderten JSON-Bytes. Der Katalog muss als freigegeben gekennzeichnet sein. Eine gültige Signatur belegt die Freigabe durch den Besitzer des konfigurierten Schlüssels. Der Import prüft die Kompatibilität, Datenstruktur und Versionsfolge, bevor er die Datei auf demselben lokalen Dateisystem atomar aktiviert. Beim Lesen prüft die App die Signatur erneut. Wenn ein installiertes Paket beschädigt oder inkompatibel ist, verwendet sie die höchste intakte Revision oberhalb der eingebauten Version oder den mitgelieferten Stand. Der Import speichert ausschließlich Wissensdaten und verändert keine Lernbeobachtungen oder Aufgaben.
