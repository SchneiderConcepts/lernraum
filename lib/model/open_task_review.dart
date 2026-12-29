/// Follow-up questions for the original open tasks, keyed by goal and
/// one-based position in the curriculum resource. Never used for scoring.
const openTaskReview = <String, String>{
  'M1.01.3': 'Zähle beide Gruppen noch einmal. Sind es auch nach dem Umlegen zusammen 16?',
  'M1.02.2': 'Zeige für jeden Stift genau einen Strich. Fehlt einer oder hast du einen doppelt gezählt?',
  'M1.05.2': 'An welcher Stelle deiner Geschichte kommen drei Dinge dazu?',
  'M1.06.2': 'Wo beginnt die nächste Einheit? Zeige, wie du ohne Lücken misst.',
  'M1.07.2': 'Welcher Zeiger soll sich bis acht Uhr einmal ganz drehen?',
  'M1.08.2': 'Was ändert sich auf dem Rückweg bei links und rechts?',
  'M1.09.2': 'Zeige, auf welcher Fläche der Würfel liegen bleibt. Was passiert beim Ball?',
  'M1.10.2':
      'Zeige zwei passende Klötze. Sind beide gleich weit von der Linie weg?',
  'M2.01.3':
      'Zeige in deiner Zeichnung, was die 4 in 84 und in 243 jeweils bedeutet.',
  'M2.02.3':
      'Beginnen alle Säulen auf derselben Linie? Zeige die größte Gruppe.',
  'M2.03.5': 'Wo findest du in beiden Rechnungen alle vier Gruppen mit je 16?',
  'M2.04.2': 'Verdecke die letzte Zahl. Kann jemand mit deiner Regel diese Zahl finden?',
  'M2.05.2': 'Zeige die zwei Löffel für jede Person. Bleibt ein Platz leer?',
  'M2.06.4': 'Wie hast du die Minuten in Sekunden umgerechnet? Prüfe eine ganze Minute.',
  'M2.07.3': 'Wo steht der kurze Zeiger zwischen zwei vollen Stunden?',
  'M2.08.2': 'Zeige ein Quadrat am Würfel. Was gehört zur Fläche und was zum ganzen Körper?',
  'M2.09.2': 'Wo liegt die Null am Lineal? Miss vom anderen Ende noch einmal.',
  'M2.10.2': 'Zeige den kürzesten Teil, der sich wiederholt. Passt er auch an der nächsten Stelle?',
  'M3.02.3':
      'Zeige für jede Brotsorte alle Beläge. Ist eine Kombination doppelt?',
  'M3.03.4': 'Multipliziere dein Ergebnis mit 3. Erhältst du wieder 156?',
  'M3.05.3': 'Wo sitzen die drei Erwachsenen? Zeige, warum ein Boot weniger nicht reicht.',
  'M3.06.5': 'Stehen Schätzung und Messwert in derselben Einheit? Wie weit liegen sie auseinander?',
  'M3.07.3':
      'Steht der Stundenzeiger um 14 Uhr 37 noch genau auf der Zwei? Begründe.',
  'M3.08.2':
      'Zeige zu jedem Würfel links das Gegenstück rechts. Passt auch die Höhe?',
  'M3.09.2': 'Prüfe jede Ecke mit dem Geodreieck. Welche Seiten müssen gleich lang sein?',
  'M3.10.3': 'Fahre einmal um das ganze Heft. Welche Seiten hast du zweimal in der Rechnung?',
  'M4.01.4': 'Zeige die beiden leeren Stellenwerte. Was passiert, wenn du eine Null weglässt?',
  'M4.02.4':
      'Wie kannst du beide Zerlegungen an gleich großen Ganzen vergleichen?',
  'M4.03.2': 'Warum kann trotz der vielen blauen Kugeln zuerst eine andere Farbe kommen?',
  'M4.05.3':
      'Zeige den Bedarf pro Person. Wie gelangst du damit zur Gesamtmenge?',
  'M4.06.4': 'Zeige auf deiner Zeichnung einen Quadratzentimeter. Wie viele Quadratmillimeter enthält er?',
  'M4.08.2': 'Welche Flächen teilen nach dem Falten eine Kante? Können sie gegenüberliegen?',
  'M4.09.3': 'Fahre auch an der Einbuchtung entlang. Hast du jede Randstrecke genau einmal gezählt?',
  'M4.10.2': 'Um welchen Faktor hast du jede Strecke verkleinert? Prüfe auch die zweite Richtung.',
  'D1.01.2':
      'Spielt eure Regel vor. Woran merkt ein stilles Kind, dass es dran ist?',
  'D1.01.3': 'Welche Idee hatte dein Gegenüber? Erzähle sie noch einmal.',
  'D1.02.2': 'Zeigt eure Grüße ohne Worte. Woran erkennt man den Unterschied?',
  'D1.02.3':
      'Zeige mit den Händen, wie groß etwas ist. Passt deine Stimme dazu?',
  'D1.03.3':
      'Zeige das Wort, das dir sagt, was du tun sollst. Hast du es so gemacht?',
  'D1.04.2': 'Welches Geräusch passt zu welcher Stelle der Geschichte?',
  'D1.04.3':
      'Was hat dich neugierig gemacht? Zeige das Bild oder erzähle die Stelle.',
  'D1.05.2': 'Was hast du in der Pause gemacht? Zeige die Stelle im Bild oder lies sie vor.',
  'D1.05.3': 'Zeige im Bild, wer etwas macht. Wo steht das in deinem Satz?',
  'D1.06.2':
      'Wo war der Ball zuerst und wo am Ende? Fehlt dazwischen ein Stück?',
  'D1.06.3': 'Was kam aus der Schultasche? Kann jemand das mit deinem Wort genau erkennen?',
  'D1.07.2': 'Sprich das Wort langsam. Was hörst du zuerst und wie oft klatschst du insgesamt?',
  'D1.07.3': 'Vergleiche den ersten Buchstaben und das letzte Zeichen mit der Vorlage.',
  'D1.08.2': 'Zeige den Buchstaben, den du beim zweiten Schreiben besonders geprüft hast.',
  'D1.08.3': 'Sprich beide Wörter. Was ändert sich mit dem ersten Laut?',
  'D1.09.2':
      'Zeige zuerst ein Ding und dann mehrere. Wie ändert sich das Wort?',
  'D1.09.3': 'Vergleiche Haus und Häuschen. Wo stehen die zwei Punkte?',
  'D1.10.2': 'Hört noch einmal zu. Welcher Buchstabe hat euch überrascht?',
  'D1.10.3': 'Wo hört der erste Gedanke auf? Zeige die Stelle für den Punkt.',
  'D2.01.2': 'Spielt eine Runde nach eurer Regel. Kommt jedes Kind zum Zug?',
  'D2.01.3':
      'Was habt ihr beide vorgeschlagen und worauf habt ihr euch geeinigt?',
  'D2.02.2': 'Welches Merkmal hilft, die Fundsache wiederzuerkennen?',
  'D2.02.3': 'Kann jemand das Gefühl an deiner Stimme erkennen, obwohl die Wörter gleich bleiben?',
  'D2.03.2': 'Lies noch einmal mit Pausen. Kann jemand die Schritte in der richtigen Reihenfolge ausführen?',
  'D2.04.2': 'Zeigt die spannendste Stelle. Wie helfen dabei eine Pause oder ein Geräusch?',
  'D2.04.3': 'Welches Angebot beantwortet eine Frage? Welches erzählt eine Geschichte?',
  'D2.05.2':
      'Kann dein Gast ohne Nachfragen sagen, wann und wo ihr euch trefft?',
  'D2.05.3': 'Was überrascht die Figur? Wie wirkt sich das auf das Ende aus?',
  'D2.06.2': 'Was genau soll jemand mitbringen oder holen? Zeige das Wort in der Nachricht.',
  'D2.06.3':
      'Lies die alte und die neue Stelle vor. Was versteht man jetzt leichter?',
  'D2.07.2': 'Kann jemand beide Wörter ohne Vorlage lesen? Vergleiche die Buchstaben mit der Vorlage.',
  'D2.07.3': 'Sprecht die Reimwörter laut. Klingen die Enden wirklich gleich?',
  'D2.08.3': 'Markiere in jedem neuen Wort die Tür. Wo treffen die Wortteile aufeinander?',
  'D2.09.3': 'Zeige in jedem Wort den Stamm „mal“. Geht es überall ums Malen?',
  'D2.10.3': 'Welches Wort steht jetzt am Anfang der Frage? Prüft auch das letzte Zeichen.',
  'D3.01.2': 'Kann jemand nach deiner Meldung den Ort nennen und erklären, was zu tun ist?',
  'D3.01.3': 'Welche Idee jeder Seite steckt in eurem Beschluss?',
  'D3.02.2': 'Zeige eine passende Geste. Woran erkennt das Publikum, wofür du den Gegenstand nutzt?',
  'D3.02.3':
      'Was ändert sich bei der Anrede? Welche Information bleibt gleich?',
  'D3.03.2': 'Zeige die beiden Fundstellen. Welche beantwortet die Frage nach der Zeit?',
  'D3.04.2': 'Spielt die Stelle aus der anderen Sicht. Was verändert sich?',
  'D3.04.3': 'Nenne eine Entscheidung jeder Figur. Was ist ähnlich und was verschieden?',
  'D3.05.2': 'Was ist am Ende anders als zu Beginn? Zeige die Stelle, an der sich etwas ändert.',
  'D3.05.3': 'Probiert die Anleitung ohne weitere Erklärung aus. Wo fehlt noch ein Schritt?',
  'D3.06.2':
      'Kann ein jüngeres Kind Zeit und Ort in deiner Ankündigung finden?',
  'D3.06.3':
      'Zeigt die geänderte Stelle. Wo würde dieselbe Verbesserung noch helfen?',
  'D3.07.2':
      'Sprich die verlängerte Form. Welchen Mitlaut hörst du jetzt deutlicher?',
  'D3.07.3':
      'Markiere den kurzen Selbstlaut und den doppelten Mitlaut direkt danach.',
  'D3.08.3': 'Welche Schreibstelle konntest du ableiten und welche hast du nachgeschlagen?',
  'D3.09.2': 'Vergleiche das alte und das neue Wort. Woran erkennst du die neue Wortart?',
  'D3.09.3':
      'Spielt zwei Bewegungen vor. Welches Wort zeigt das Tempo genauer?',
  'D3.10.2':
      'Zeige das Wort, das sich mit der Zeit verändert. Welches bleibt gleich?',
  'D3.10.3':
      'Verschiebe die ganze Wortgruppe. Welche Wörter müssen zusammenbleiben?',
  'D4.01.2': 'Wo berücksichtigt euer Plan beide Anliegen? Wie prüft ihr später, ob er funktioniert?',
  'D4.01.3': 'Wiederhole zuerst das Anliegen der anderen Person. Wie formulierst du dann deine Bitte?',
  'D4.02.2': 'Welche Stelle kannst du für jüngere Kinder mit einem Beispiel verständlicher machen?',
  'D4.02.3': 'Was erfahren die Zuhörenden erst durch die Nachfrage?',
  'D4.03.2': 'Zeige im Text, welche Angabe für die Wahl deiner Route entscheidend ist.',
  'D4.03.3': 'Welcher Satz hilft dir bei der Bedeutung? Wie hast du deine Vermutung geprüft?',
  'D4.04.2': 'Lies den Satz vor, der deine Deutung der Figur stützt.',
  'D4.04.3': 'Welche Aussage kannst du im Buch prüfen und welche ist eine persönliche Empfehlung?',
  'D4.05.2':
      'Welche Frage beantwortet dein Text? Woher stammt die Information?',
  'D4.05.3':
      'Sind trotz der neuen Form alle wichtigen Angaben der Notiz erhalten?',
  'D4.06.2':
      'Lies beide Fassungen vor. Welches neue Wort macht den Inhalt genauer?',
  'D4.06.3': 'Zeige je eine Stelle, an der du den Inhalt und die Schreibweise geprüft hast.',
  'D4.07.2': 'Welches verwandte Wort macht die schwierige Stelle hörbar?',
  'D4.08.2':
      'Begründe für ein Wort, warum du gerade diese Prüfhilfe gewählt hast.',
  'D4.08.3': 'Welche zweite Quelle bestätigt oder widerlegt den Vorschlag?',
  'D4.09.3': 'Ersetze das genaue Verb durch „machen“. Welche Information geht verloren?',
  'D4.10.3': 'Zeige Anfang und Ende der gesprochenen Wörter. Wo steht der Begleitsatz?',
};
