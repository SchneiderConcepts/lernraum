# Wie aussagekräftig sind die Lernbeobachtungen?

Prüf- und Quellenbericht für Lernraum 0.8 · 18. Dezember 2026

**Stand der Prüfung.** Der Bericht verbindet die [Projektentscheidungen zu Lernstand und Evaluation](originalchats-abgleich.md) mit einer internen Prüfung des Ausgangsstands 0.7. Die folgenden Prüffälle sind fachliche Empfehlungen für die Weiterentwicklung. Die unabhängige Begutachtung der Inhalte, die Erprobung mit Kindern und ein Wirksamkeitsnachweis stehen aus.

## Grenzen des bisherigen Katalogs

Im Stand `8455660` war das Kriterium für Festigung bei **56 von 80 Lehrplanzielen** selbst mit durchgehend richtigen Antworten unerreichbar. Die [Regeln](../assets/workshops.json) verlangten unter anderem drei verschiedene Aufgaben und zwei Darstellungsformen. Das [Lehrplanmodul](../lib/controller/curriculum_controller.dart) kennzeichnete Zahleneingaben als symbolisch und alle anderen bewerteten Aufgaben einschließlich der Anwendungen als Text.

| Hindernis im Stand 0.7 | Mathematik | Deutsch |
| --- | ---: | ---: |
| Weniger als drei verschiedene bewertete Aufgaben | 14 | 22 |
| Nur eine erfasste Darstellung | 10 | 40 |
| Mindestens eines der beiden Hindernisse | 16 | 40 |

Zur Nachprüfung je Ziel in [den Unterrichtsaufgaben](../assets/curriculum/) die Zahlen-, Auswahl- und Reihenfolgeaufgaben zählen. Aus [den Lernwegen](../assets/paths/) die Grundanwendung und jede Variante genau einmal hinzurechnen. Ein Ziel ohne Zahleneingabe hatte nur die Kennung für Text. Beide Hindernisse können gemeinsam auftreten. Runden und Werkstätten haben eigene Kompetenzkennungen. Für jede neue Katalog- und Regelversion erneut prüfen, welche Zustände sich mit den tatsächlich verfügbaren Aufgaben erreichen lassen.

**Folgerung für den Bericht.** Fehlen unterschiedliche Aufgaben oder Darstellungen, ist die Datenlage begrenzt. Dies darf dem Kind nicht als Lernschwäche zugeschrieben werden. Eine Schreibaufgabe braucht andere Nachweise als eine Rechnung. Blind zugänglicher Text und die entsprechende Grafik können denselben mathematischen Inhalt vermitteln. Ein Wechsel des Hilfsmittels allein liefert keine zweite fachliche Beobachtung.

## Festigung und Transfer getrennt prüfen

Der [IES-Leitfaden zu Übung und Wiederholung](https://ies.ed.gov/ncee/wwc/PracticeGuide/1) empfiehlt verteiltes Üben, aktiven Abruf und den Wechsel zwischen vorgerechneten Beispielen und eigenen Lösungen. [Butler (2010)](https://pubmed.ncbi.nlm.nih.gov/20804289/) untersuchte nach einer Woche bekannte Fragen und neue Schlussfolgerungen getrennt. Das liefert eine brauchbare Unterscheidung für die Prüfung. Die konkreten Zeitabstände, Prozentwerte und Fehlerschwellen in Lernraum sind Erprobungsparameter.

| Beobachtung | Zulässige Aussage und Gegenprobe |
| --- | --- |
| Ein Kind löst nach einem gezeigten Beispiel die ursprüngliche Aufgabe. | Die Lösung gelang mit fachlicher Hilfe. Bei der nächsten Aufgabe die Hilfe zurücknehmen und bei Bedarf wieder anbieten. |
| Ein Kind löst dieselbe Aufgabe an einem späteren Tag erneut selbstständig. | Hinweis auf Behalten dieser Aufgabe. Für Festigung weitere Aufgaben zum selben Ziel, zeitlichen Abstand und wechselnde Kontexte prüfen. |
| Ein Kind begründet in einer neuen Situation eine passende Lösung beim ersten Versuch. | Ein einzelner Transferhinweis. Prüfen, ob die Aufgabe eine eigene Strategieentscheidung verlangt. Ein Austausch von Namen oder Zahlen genügt dafür allein nicht. |
| Die richtige Lösung folgt erst nach Auflösung, früherem Fehlversuch oder einem fachlichen Tipp zur Prüfaufgabe. | Als weiteren Übungserfolg ausweisen. Bei gekürzter Historie auf den bekannten Beobachtungszeitraum beschränken. Die erstmalige Begegnung kann unbekannt sein. |

Festigung und Transfer können unabhängig voneinander sichtbar werden. Ein Kind kann einen neuen Zusammenhang sofort erkennen und ihn später wieder vergessen. Auch die passende Auswahl von Ergebnis und Begründung kann zufällig gelingen. Eine offene Erklärung im Gespräch und eine spätere unbekannte Aufgabe erhöhen die Aussagekraft.

## Fehler als Anlass für die nächste Handlung

Der [österreichische Lehrplan, Anlage 1, neunter Teil A](https://www.ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Anlage=1&Gesetzesnummer=10009275) verbindet mathematisches Handeln mit Darstellen und Begründen. Für Deutsch gehören unter anderem Lesestrategien, situationsgerechtes Sprechen und das Verfassen eigener Texte dazu. Die [Lernwege aus Version 0.7](lernwege-0.7.md) bieten Ansatzpunkte für folgende Prüfungen.

- **Mathematik M2.01.** Bei 56 statt 506 zunächst fragen, welche Stelle unbesetzt ist. Ein anderes Beispiel mit Hunderterplatten, leerer Zehnerspalte und Einern legen oder beschreiben. Dann zur eigenen Eingabe zurückkehren. Die Antwort allein lässt offen, ob das Kind die Null übersehen, sich vertippt oder den Stellenwert anders verstanden hat. [IES zu systematischer Anleitung, Darstellungen und Rückmeldung](https://ies.ed.gov/ncee/wwc/PracticeGuide/26)
- **Deutsch D1.07.** Bei einer unpassenden Anlautwahl zwei Wörter langsam vergleichen und den ersten Laut isolieren. Danach ein neues Wort anbieten. Aussprache, Buchstabenname und Laut unterscheiden. Bei Leseaufträgen erfragen, welche Textstelle die Antwort stützt. Eine Auswahl zum Schreiben prüft nur einen Teilaspekt. Für Planung, Formulierung und Überarbeitung braucht es eigene Texte und menschliche Rückmeldung. [IES zu frühen Lesefertigkeiten](https://ies.ed.gov/ncee/wwc/PracticeGuide/21) und [Schreiben](https://ies.ed.gov/ncee/wwc/PracticeGuide/17) geben Anregungen aus dem englischsprachigen Unterricht. Die Übertragung auf österreichisches Deutsch ist fachlich zu prüfen.
- **Zweiteilige Aufgabe.** Fällt nur die Begründung schwer, mit einer konkreten Frage nach dem Lösungsweg weiterarbeiten. Bei passender Begründung und falschem Ergebnis den Rechenschritt oder die Textstelle nochmals prüfen. Bei zwei unpassenden Antworten einen kleineren Einstieg anbieten. Keine der Kombinationen beweist eine Ursache. Fehlende Eingabe, Überspringen, Pause und technische Fehler separat behandeln. [Karpicke u. a. (2014)](https://learninglab.psych.purdue.edu/downloads/2014/2014_Karpicke_etal_JARMAC.pdf) zeigen in Grundschulexperimenten, wie gezielte Fragen den Abruf erleichtern können.

## Inklusiver Zugang

Für die native App gelten als Prüfziel die anwendbaren Kriterien A und AA der [WCAG 2.2](https://www.w3.org/TR/WCAG22/), mit [WCAG2ICT](https://www.w3.org/TR/wcag2ict-22/) als Auslegungshilfe. Die [W3C-Hinweise zu kognitiver Zugänglichkeit](https://www.w3.org/TR/coga-usable/) ergänzen den [Geräteprüfplan](barrierefreiheit.md).

1. Einen Lernweg mit Tastatur, Screenreader, Vergrößerung und ohne Ton durchlaufen. Zurückkehren, Reihenfolge und Eingabe prüfen. Fokus, Fehlermeldung und nächster Schritt müssen auffindbar sein. Bedienhilfen dürfen die Selbstständigkeit nicht herabsetzen.
2. Prüfen, ob Bildbeschreibung oder Vorlesen die Lösung verrät oder die geprüfte Fertigkeit verändert. Beispielhaft kann eine vorgelesene Geschichte Hörverstehen zeigen, während selbstständiges Entziffern offen bleibt. Bei Aufgaben, die als Text ihren Zweck verlieren, verlangt WCAG 1.1.1 mindestens eine beschreibende Kennzeichnung. Zusätzlich einen fachlich geeigneten alternativen Lernweg erproben.
3. [Offline-Stimmen](audio-offline.md) mit österreichischen Fachpersonen und Kindern prüfen. Beispiele sind isolierte Laute, Zahlen mit Nullstellen, Maßeinheiten und Uhrzeiten. Die Modellkarte der [deutschen Thorsten-Stimme](https://huggingface.co/Thorsten-Voice/Piper-Thorsten-CC0) dokumentiert Herkunft und Lizenz. Eine österreichische Ausspracheprüfung steht aus.

## Was unabhängig zu prüfen bleibt

- **Fachprüfung.** Österreichische Primarstufenlehrkräfte, Fachpersonen für Mathematik, Deutsch und inklusive Bildung lösen die Aufgaben ohne Lösungsschlüssel. Anschließend prüfen sie zulässige Antworten, Ablenkantworten, Vorwissen, Rückmeldungen, Verknüpfungen und Barrieren. Für strittige Fälle Kennung, Version, Begründung, Korrektur und erneutes Prüfergebnis festhalten.
- **Beobachtete Erprobung.** Mit freiwillig teilnehmenden Kindern aller vier Stufen und unterschiedlichen Hilfsmitteln prüfen, welche Strategie sie tatsächlich verwendeten. Die Einschätzung unabhängiger Beobachtender mit der App-Anzeige vergleichen. Fehlzuordnungen und Frustration ebenso dokumentieren wie Erfolge.
- **Wirksamkeit.** Nach dem [Evaluationsentwurf](evaluation.md) vorab Fach, Zielgröße, Vergleichsbedingung, Stichprobe, Messzeitpunkte und Auswertung festlegen. Vergleichbare unabhängige Aufgaben vor, direkt nach und mit Abstand zur Übungsphase einsetzen. Behalten und Anwendung in unbekannten Situationen getrennt bewerten. Teilnahmeabbrüche und mögliche Nachteile berichten. Die [WWC-Prüfstandards für Ergebnismessungen](https://ies.ed.gov/ncee/wwc/Docs/referenceresources/Final_WWC-HandbookVer5.0-0-508.pdf#page=22) erläutern die Risiken zu enger Übereinstimmung von Training und Test. Eine Studie erfordert ein eigenes Einwilligungs-, Ethik- und Datenschutzkonzept außerhalb des regulären App-Betriebs.
