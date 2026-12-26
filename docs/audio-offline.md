# Texte offline vorlesen

In Runden und Werkstätten steht **Vorlesen** direkt an der Aufgabe. Beim Vorlesen erscheinen **Stopp** und **Langsam**. Über **Übung wechseln** lassen sich die Lautsprecher für einzelne Bausteine einschalten. Bei Laut- und Leseübungen sind sie direkt sichtbar. Lerntexte bleiben während der Wiedergabe sichtbar. In Profilen der 1. Schulstufe beginnt der Arbeitsauftrag automatisch. Die App beendet laufende Ausgabe beim Aufgabenwechsel oder wenn sie inaktiv wird. Sobald die Wiedergabe mit der optionalen Linux-Stimme beginnt, erscheint der Hinweis **Piper-Stimme**. Die synthetische Aussprache einzelner Wörter kann abweichen.

## Einstieg ohne Lesekenntnisse

Unter **Sprache und Anzeige → Aufträge und Rückmeldungen vorlesen** gelten die Optionen **Automatisch in der 1. Schulstufe**, **Immer automatisch** und **Nur auf Wunsch** je Profil. Bei erkannter Bildschirmlesehilfe bleibt die Automatik aus. Auf der Startseite erklären Lautsprecher den Einstieg. Aufträge, Antwortmöglichkeiten und Rückmeldungen lassen sich beim Üben anhören. Das Profil bestimmt die Automatik auch beim Üben in einer anderen Schulstufe. Bei **Eine Sache nach der anderen** führt der Pfeil vom Auftrag zu den Antwortmöglichkeiten in der Lehrplanansicht. Die Bedienung bleibt ohne Ton möglich.

Beim Lesen bleibt der eigentliche Lesetext bis zum Antippen still. Eine erfolgreiche Wiedergabe der Lesepassage oder ihrer Antwortkarten wechselt für diesen Versuch zum Hörverstehen. Die App erkennt keine außerhalb der App eingesetzten Lesehilfen. Das bloße Anhören eines mathematischen Arbeitsauftrags ist keine fachliche Hilfestellung.

## Optionale Piper-Stimme unter Linux

Im Projektordner einmal als Benutzer ohne Administratorrechte ausführen.

```bash
bash tools/setup-linux-voice.sh
```

Benötigt werden Python 3 mit venv und pip, curl, sha256sum, passende Binärpakete sowie zum Anhören paplay oder aplay. Das [Einrichtungsskript](../tools/setup-linux-voice.sh) legt eine getrennte Python-Umgebung unter `voices/engine` an. Es verwendet beim ersten Einrichten piper-tts 1.9.2, prüft die beiden Stimmdateien anhand festgelegter SHA-256-Werte und synthetisiert eine kurze Testdatei. Vorhandene abweichende Stimmdateien führen zum Abbruch. Die Python-Abhängigkeiten werden bei der Einrichtung über pip bezogen. Sie sind separat vom Flutter-Paket zu prüfen und zu aktualisieren. Die Stimme ist im Debian-Paket nicht enthalten.

Anschließend unter **Sprache und Anzeige** die Einstellung **Lokale Piper-Stimme bevorzugen** und **Stimme ausprobieren** prüfen. Die Stimme spricht redaktionelle Arbeitsaufträge. Ein Sprachmodell, das selbst Antworten formuliert, wird dafür nicht benötigt.

Für eine natürlichere Ausgabe kann eine erwachsene Person den Piper-Befehl `piper` unabhängig von Lernraum installieren, zum Beispiel über `pipx install piper-tts`. Die App erkennt ihn aus dem systemseitigen `PATH` und unter `~/.local/bin/piper`. Die empfohlene Stimme **Piper-Thorsten-CC0** ist Standarddeutsch aus Deutschland. Sie hat keine österreichische Aussprachevariante. Die beiden benötigten Dateien heißen `de_DE-thorsten_cc0-medium.onnx` und `de_DE-thorsten_cc0-medium.onnx.json`. [Piper, CLI-Dokumentation](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/CLI.md) · [Thorsten-Voice, Modellkarte und Dateien](https://huggingface.co/Thorsten-Voice/Piper-Thorsten-CC0)

Beide Dateien in den Ordner `~/.local/share/lernraum/voices/` legen. Falls `XDG_DATA_HOME` gesetzt ist, liegt der Ordner unter `$XDG_DATA_HOME/lernraum/voices/`. Wer bereits ein anderes lokales deutsches Piper-Modell verwaltet, kann beim Start über `LERNRAUM_PIPER_MODEL` dessen absoluten `.onnx`-Pfad angeben. Die passende `.onnx.json` liegt daneben. Unterstützt sind deutsche eSpeak-Phonemizer-Konfigurationen. Lernraum installiert keine Programme und lädt keine Stimme nach.

Die App übergibt den redaktionellen Lerntext über die Standardeingabe an die lokale Piper-CLI. Eine kurzlebige WAV-Datei wird über die lokale PulseAudio-/PipeWire-Verbindung oder das lokale ALSA-Gerät wiedergegeben und anschließend entfernt. Bei fehlender Installation, ungeeigneter Konfiguration oder erkanntem Start- bzw. Synthesefehler wechselt die App auf die vorhandene lokale eSpeak-NG-Stimme. Falls auch diese fehlt, bleibt der Text zugänglich und die App meldet die fehlende lokale Stimme. Die Synthese arbeitet ohne Lernprofile, Mikrofon und Cloud-Dienst. [Piper, Modell- und CLI-Konfiguration](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/CLI.md)

Der aktuelle OHF-Piper-Code steht unter GPL-3.0-or-later. Der Autor veröffentlicht das empfohlene Modell und seine Konfiguration unter CC0 1.0 und dokumentiert die Trainingsherkunft. Engine und Modell werden für diese Option unabhängig von Lernraum bereitgestellt. Andere Stimmen können abweichende Rechte und Bedingungen haben. [Piper, Lizenzübersicht](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/LICENSING.md) · [Modellkarte, Herkunft und CC0](https://huggingface.co/Thorsten-Voice/Piper-Thorsten-CC0#license)

## Hörprobe und Tempo

Unter **Sprache und Anzeige** lässt sich die Stimme ausprobieren. Beim mitgelieferten Einrichtungsskript und einer lokalen FFmpeg-Installation verarbeitet die App die Sprachdatei des Standardmodells mit 22.050 Hz. Die Tonhöhe steigt, während der Tempofilter die Wiedergabe verlangsamt. **Langsam** lässt noch mehr Zeit. Die Hörprobe ist eine bearbeitete synthetische Stimme. Das Modell selbst bleibt unverändert. Ohne FFmpeg oder mit einem eigenen Modell steuert die App das Tempo direkt über Piper.

## Android, iOS, Windows und macOS

Auf den übrigen Zielplattformen bleiben die Betriebssystemstimmen der bestehende Wiedergabeweg. Unter den passenden Stimmen hat Deutsch (Österreich) Vorrang vor Deutsch (Deutschland). Android berücksichtigt ausschließlich ausdrücklich als netzunabhängig ausgewiesene Stimmen. Die Verfügbarkeit hängt von den installierten Stimmen und dem Gerät ab. Der gerätespezifische Offlinebetrieb der übrigen Betriebssystemstimmen und die Verständlichkeit der Aussprache für österreichische Volksschulkinder sind auf Zielgeräten zu prüfen. [Android, Voice-API](https://developer.android.com/reference/android/speech/tts/Voice#isNetworkConnectionRequired()) · [Apple, installierte Stimmen](https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoice/speechvoices()) · [Flutter-TTS](https://pub.dev/packages/flutter_tts)

Beim Vorlesen eines Lesetexts wird die Lösung weiterhin im gleichen Aufgabenweg ausgewählt. Ein vorgelesener Text liefert andere Hinweise über den Lernstand als ein selbst gelesener Text. Die [fachliche Prüfung](fachpruefung.md) erläutert diese Grenze und den Umgang mit assistiver Bedienung.

## Prüfergebnisse unter Linux

Die automatisierten Tests decken die Modellsuche, lokale Übergabe und Wiedergabe, Fehler mit Rückfall sowie das Stoppen ohne nachträglichen Start der Ersatzstimme ab. Die echte Piper-CLI 1.9.1 mit Thorsten-CC0 erzeugte in einem zusätzlichen lokalen Test eine WAV-Datei mit 22.050 Hz. Die Systemaufrufverfolgung zeigte bei der Synthese keine IPv4- oder IPv6-Sockets. Ein zweiter Test führte dieselbe Engine mit dem Flutter-Adapter und stummer Wiedergabe über den lokalen PulseAudio-/PipeWire-Socket aus. Die Tests ersetzen keine Hörprobe mit der Zielgruppe.

Mathematik-Runden und bewertete Aufgaben in der Zahlenwerkstatt bieten dieselbe lokale Vorlesefunktion wie die Leserunden. Gelesen werden die sichtbare Aufgabenstellung und bei Rechenaufgaben gegebenenfalls die sichtbare Gleichung mit offenem Ergebnis. Bei Auswahlaufgaben werden auch die Antwortmöglichkeiten vorgelesen. Datendarstellungen geben ihre sichtbaren Ausgangswerte wieder. Für grafische Darstellungen stehen die vorhandenen Textbeschreibungen zur Verfügung. Die Verfügbarkeit hängt von der lokal installierten Stimme ab.

Die App übernimmt die Systemvorgabe für hohen Kontrast in hellem und dunklem Design. Bei reduzierter Bewegung gemäß Systemvorgabe erscheinen Seitenwechsel und aufklappbare Bereiche ohne Übergangsanimation. Ein Widget-Test prüft den Wechsel dieser Systemeinstellungen. Die Nutzung mit den jeweiligen Bildschirmlesern und Stimmen der fünf Zielsysteme muss auf Geräten geprüft werden.
