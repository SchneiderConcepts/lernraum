# Lernbegleiter und Anzeige in Version 0.2.1

Über „Anzeige“ am Startbildschirm lässt sich Hell, Dunkel oder die Geräteeinstellung wählen. Die App merkt sich die Auswahl auf diesem Gerät.

In Werkstätten und Runden zeigt „Lernbegleiter“ kurze, aufgabenbezogene Hilfen. Diese funktionieren von Anfang an offline. Bei einer optional verbundenen lokalen KI erscheint eine Kennzeichnung, wenn sie die Strategie gewählt hat. Die fachliche Prüfung der Antworten bleibt in der App.

Im entsperrten Bereich „Für Begleitpersonen“ lässt sich unter „Lernbegleiter und API“ ein kompatibler Dienst auf demselben Gerät einrichten. Die App akzeptiert einen Port auf der festen Adresse 127.0.0.1. Der Dienst muss `/v1/chat/completions` verstehen. Für Ollama das Modell lokal installieren und den Cloud-Zugriff über `OLLAMA_NO_CLOUD=1` oder die Serverkonfiguration abschalten. Die App installiert keine Modellsoftware. [Ollama API](https://docs.ollama.com/api/openai-compatibility) · [Ollama FAQ, Cloud-Funktionen](https://docs.ollama.com/faq)

Der Dienst erhält nur eine feste Liste erlaubter Strategien und die Art der Aufgabe. Texteingaben, Antworten, Profile und Berichte bleiben in der App. Die Antwort muss einer erlaubten Strategie entsprechen. Bei Störungen und am Limit bleibt der lokale Tipp sichtbar. Externe Dienste sind gesperrt. Der Einsatz eines weiterleitenden lokalen Proxys gehört nicht zum unterstützten Betrieb. Ein optionaler API-Schlüssel bleibt bis zum Beenden der App im Arbeitsspeicher. Schlüssel für einen Dienst auf einem anderen Gerät gehören nicht in dieses Feld.

Pro Anfrage reserviert die App 528 Token und fordert höchstens 16 Ausgabe-Token an. Die Tokenreserve und der eingetragene Schätzpreis je Million Token bestimmen die Kostenanzeige und Tagesgrenze. Ein kostenloser lokaler Dienst kann mit dem Preis null eingetragen werden. Die App speichert die Reservierung vor der Anfrage und zählt fehlgeschlagene Anfragen mit. Die Beträge sind eine rechnerische Schätzung für diese App und keine Abrechnung eines Anbieters. Der lokale Test prüft das Protokoll und die Budgetgrenze mit einem Testserver.
