# Lizenzprüfung vor der Veröffentlichung

Die Projektleitung hat die Zustimmung aller Beteiligten zur Veröffentlichung des aktuellen Stands bestätigt. Dieser Überblick ergänzt die [Lizenztexte](../LICENSE.md).

## Eigene Beiträge

Die [Lizenzübersicht](../LICENSE.md) ordnet Code und Inhalte getrennten Standardlizenzen zu. Die [Zusatzerlaubnis](../LICENSES/Zusatzerlaubnis.md) regelt die bezahlte fachliche Arbeit. Sie beschränkt keine weitergehenden Rechte der Standardlizenzen. Insbesondere erlaubt PolyForm die Nutzung durch Bildungseinrichtungen unabhängig von der Finanzierung.

- Bei neuen Beiträgen die Zustimmung der Rechteinhaber für Code, Aufgaben, Texte, Übersetzungen und übernommene Materialien dokumentieren.
- Die Dino-Bilder sind laut Projektleitung KI-generiert. Für jedes Motiv Anbieter, Erstellungszeitpunkt, damalige Nutzungsbedingungen und gegebenenfalls verwendete Vorlagen dokumentieren. Auch App-Symbole prüfen.
- Die öffentliche Versionsgeschichte beginnt mit dem zusammengeführten Projektstand. Frühere Entwicklungsstände bleiben zum Schutz persönlicher Daten privat.
- Für die Außendarstellung eignet sich „kostenloses Community-Projekt“. Bei einem kommerziellen Nutzungsausschluss entfällt die Bezeichnung Open Source nach [OSI, Punkt 6](https://opensource.org/osd). Siehe auch [GitHub zum fehlenden Lizenztext](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository).

## Fremdbestandteile

Das [Inventar](lizenzinventar.csv) erfasst aufgelöste Dart- und Flutter-Pakete einschließlich Entwicklungswerkzeugen sowie die npm-Einträge des Prototyps. Es hat Vorrang, was in den jeweiligen Originaltexten steht. Die Rechte der Dritten bleiben eigenständig. Ein projektweites kommerzielles Verbot kann deren eigenständig verfügbare Bestandteile nicht umwidmen.

- Flutter und viele Plugins verwenden BSD-3-Clause. flutter_tts und yaml verwenden MIT, cryptography verwendet [Apache-2.0](https://www.apache.org/licenses/LICENSE-2.0). Diese Lizenzen erlauben kommerzielle Nutzung unter Bedingungen. Copyright-, Lizenz- und Haftungshinweise erhalten. Bei Apache auch Änderungen kennzeichnen und gegebenenfalls NOTICE weitergeben.
- Der Browser-Prototyp verwendet npm-Pakete als Entwicklungswerkzeuge. Vor Übernahme von Bestandteilen in eine Auslieferung die jeweilige Lizenz prüfen, insbesondere die dateibezogenen Pflichten der MPL-2.0.
- Die Linux-Erstellung enthält Flutter-Hinweise in data/flutter_assets/NOTICES.Z. Vor einer Auslieferung die Hinweise zugänglich machen und gegen die tatsächlich enthaltenen Bibliotheken, Schriften, Symbole und Plattformkomponenten prüfen. Das Inventar ist keine vollständige Prüfung aller nativen Endprodukte.
- [Piper und Stimme](audio-offline.md) sind optional und separat eingerichtet. Für die dokumentierte Kombination gelten unterschiedliche Bedingungen für Engine und Modell. Eine spätere Bündelung separat prüfen.
