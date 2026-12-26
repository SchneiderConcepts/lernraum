const mathRows = {
  3: [
    [240, '+', 350, 'Addiere die Hunderter und die Zehner getrennt.'],
    [540, '−', 120, 'Nimm zuerst einen Hunderter weg.'],
    [7, '×', 8, 'Du kannst mit 5 Gruppen anfangen und dann 2 Gruppen ergänzen.'],
    [72, '÷', 8, 'Suche die passende Aufgabe aus der 8er-Reihe.'],
    [478, '+', 35, 'Ergänze zuerst bis 480.'],
    [610, '−', 37, 'Rechne in Schritten bis 600 und dann weiter zurück.'],
    [6, '×', 9, 'Denke zuerst an 6 mal 10.'],
    [63, '÷', 7, 'Überleg, wie oft 7 in 63 steckt.'],
    [325, '+', 176, 'Beginne mit dem Hundertersprung.'],
    [802, '−', 156, 'Nimm zuerst 100 weg und zerlege den Rest.'],
  ],
  4: [
    [2800, '+', 3500, 'Rechne zuerst in Tausendern, dann in Hundertern.'],
    [8030, '−', 270, 'Gehe zuerst zurück bis 8000.'],
    [36, '×', 6, 'Zerlege 36 in 30 und 6.'],
    [144, '÷', 6, 'Zerlege 144 in 120 und 24. Beide Teile kannst du durch 6 teilen.'],
    [17400, '+', 7600, 'Ergänze zuerst bis 18000.'],
    [50300, '−', 890, 'Gehe zuerst bis 50000 zurück.'],
    [125, '×', 8, 'Zerlege 125 in 100, 20 und 5.'],
    [560, '÷', 7, 'Überleg zuerst, wie oft 7 in 56 steckt.'],
    [475000, '+', 25000, 'Fasse beide Zahlen als Tausender zusammen.'],
    [708000, '−', 18000, 'Gehe in Tausenderschritten zurück.'],
  ],
};

const introductions = {'+': 'Zähle zusammen.', '−': 'Nimm weg.', '×': 'Bilde gleich große Gruppen.', '÷': 'Teile gleichmäßig auf.'};

export const additionalMath = Object.values(mathRows).flatMap((rows, gradeIndex) =>
  rows.map(([a, op, b, hint], index) => {
    const grade = gradeIndex + 3;
    return {id: `g${grade}-${String(index + 1).padStart(2, '0')}`, grade, a, op, b, hint, instruction: introductions[op]};
  })
);

const texts = {
  3: [
    ['Das Lineal im Klassenzimmer', [
      'Am Mittwoch will Ada eine Karte zeichnen. Ihr Lineal ist in der Banklade unter dem Heft. Ada holt es heraus und zieht die erste Linie.',
      'Neben ihr sucht Esra auch ein Lineal. Ada reicht ihr ihres, als die Karte fertig ist.',
    ], 'Wo findet Ada ihr Lineal?', ['Unter dem Heft', 'Auf dem Fensterbrett', 'In Esras Tasche'], 0,
    'Lies den zweiten Satz im ersten Absatz.', 'detail'],
    ['Regen für das Beet', [
      'Gleich nach der großen Pause holt Matin eine Gießkanne. Als er die Tür zum Hof öffnet, trommeln Tropfen auf das Dach.',
      'Matin stellt die Kanne wieder in den Schuppen. Das Beet glänzt bereits vor Nässe.',
    ], 'Warum bringt Matin die Kanne zurück?', ['Die Kanne ist zu schwer.', 'Der Regen hat das Beet schon gegossen.', 'Der Schuppen muss ausgeräumt werden.'], 1,
    'Verbinde die Tropfen auf dem Dach mit dem nassen Beet.', 'inference'],
    ['Ein Platz für die Büchereikarten', [
      'Vor der Lesenacht schreiben alle Kinder ihre Namen auf Büchereikarten. Selin legt die fertigen Karten in einen Korb neben der Tür.',
      'Beim Hinausgehen nehmen die Kinder ihre Karten mit. Am nächsten Tag bringen sie diese in die Bücherei.',
    ], 'Was machen die Kinder beim Hinausgehen?', ['Die Karten kommen in den Korb.', 'Alle schreiben ihre Namen.', 'Die Kinder nehmen die Karten mit.'], 2,
    'Lies den zweiten Absatz und suche den Satz über das Hinausgehen.', 'sequence'],
    ['Der Hinweis am Brunnen', [
      'Vor dem Brunnen im Park steht ein kleines Schild. Darauf steht: „Das Wasser ist nur für die Pflanzen.“',
      'Mara füllt ihre Trinkflasche am Trinkbrunnen neben dem Spielplatz.',
    ], 'Wozu steht das Schild am Brunnen?', ['Es erklärt, wofür das Wasser gedacht ist.', 'Es erzählt, wann der Park gebaut wurde.', 'Es zeigt den Weg zur Bushaltestelle.'], 0,
    'Was soll eine Person wissen, bevor sie das Wasser verwendet?', 'purpose'],
    ['Die Trommel im Turnsaal', [
      'Heute probt die Gruppe im Turnsaal. Alex legt die Trommel neben die Matten und holt für jede Person einen Schlägel.',
      'Als die Probe beginnt, sitzt die Gruppe im Kreis auf den Matten.',
    ], 'Wo legt Alex die Trommel ab?', ['Neben den Matten', 'Unter der Sitzbank', 'Im Geräteraum'], 0,
    'Suche die Stelle mit dem Wort „legt“.', 'detail'],
    ['Der wackelige Turm', [
      'Bela baut einen hohen Turm. Die unteren Bausteine sind klein, obendrauf liegen breite Steine. Als Bela den Tisch berührt, rutscht der Turm zur Seite.',
      'Beim zweiten Mal legt Bela die breiten Bausteine nach unten. Der Turm bleibt stehen.',
    ], 'Was hilft der Konstruktion, stabil zu bleiben?', ['Die kleinen Steine unten', 'Die breiten Steine unten', 'Ein höherer Tisch'], 1,
    'Vergleiche, wo Bela zuerst und beim zweiten Versuch die breiten Steine platziert.', 'inference'],
    ['Ein Platz für nasse Schirme', [
      'Am Eingang zum Hort steht ein neuer Kübel. Daneben hängt ein Zettel: „Tropfende Schirme bitte hier hineinstellen. Die Schirme erst beim Heimgehen wieder mitnehmen.“',
      'Jona will seinen Schirm zuerst in die Garderobe tragen. Dann bemerkt er die Wasserflecken auf dem Boden und stellt ihn in den Kübel.',
    ], 'Weshalb steht der Kübel am Eingang?', ['Dort können Kinder Wasser zum Basteln holen.', 'Dort können nasse Schirme abtropfen.', 'Dort vergessen Kinder ihre Schirme leichter.'], 1,
    'Lies den Zettel und überlege, wo das Wasser vom Schirm landet.', 'purpose'],
    ['Ein Schiff aus Papier', [
      'Für ein Papierschiff legt Leni ein rechteckiges Blatt vor sich hin. Sie faltet es in der Mitte. Dann biegt sie die beiden Ecken am Falz nach innen. Jetzt sieht das Blatt aus wie ein kleines Dach.',
      'Leni klappt die unteren Streifen nach oben. Erst danach öffnet sie den gefalteten Hut und drückt ihn von der anderen Seite flach.',
    ], 'Was macht Leni gleich nach dem Falten in der Mitte?', ['Sie biegt die beiden Ecken am Falz nach innen.', 'Sie klappt die unteren Streifen nach oben.', 'Sie öffnet den gefalteten Hut.'], 0,
    'Such den Satz direkt nach „Sie faltet es in der Mitte“.', 'sequence'],
    ['Wer hat die Kreide geholt?', [
      'Beim Zeichnen im Hof will Ilay die blaue Kreide holen. Die Schachtel ist leer. Vom Brunnen bis zu den Stufen sieht Ilay eine dünne blaue Linie auf den Pflastersteinen.',
      'Oben auf der Stiege sitzt Mira. Ihre Finger sind blau, und vor ihr liegt ein begonnenes Hüpfspiel.',
    ], 'Woran erkennt Ilay, dass Mira wahrscheinlich mit der blauen Kreide gezeichnet hat?', ['Die Schachtel steht am Brunnen.', 'Mira trägt blaue Schuhe.', 'Miras Finger sind blau und vor ihr ist eine Zeichnung.'], 2,
    'Verbinde zwei Hinweise aus dem letzten Satz.', 'inference'],
    ['Die Jause für den Ausflug', [
      'Am Vorabend richtet Daria ihre Jause her. Sie legt ein Weckerl in die Dose und füllt die Trinkflasche. Eine Birne wickelt sie in ein Stofftuch, damit sie im Rucksack keine Druckstelle bekommt.',
      'In der Früh legt sie die Birne oben auf die Regenjacke und schließt den Rucksack vorsichtig.',
    ], 'Worin wickelt Daria die Birne ein?', ['In ein Stofftuch', 'In die Regenjacke', 'In einen Papierbogen'], 0,
    'Suche den Satz, in dem Birne und Druckstelle gemeinsam vorkommen.', 'detail'],
    ['Nachricht aus dem Fundbüro', [
      'Hallo Eren! Deine rote Haube liegt seit Dienstag beim Schulwart. Du kannst sie am Freitag in der großen Pause holen. Geh durch die Glastür neben dem Turnsaal und klopf an der zweiten Tür links.',
      'Falls du deine Haube schon gefunden hast, sag bitte im Sekretariat Bescheid. Viele Grüße, Leona',
    ], 'Warum schreibt Leona diese Nachricht?', ['Sie lädt Eren in den Turnsaal ein.', 'Sie möchte Eren eine neue Haube schenken.', 'Sie erklärt Eren, wo und wann er seine Haube holen kann.'], 2,
    'Achte darauf, welche Angaben Eren helfen, seine Haube wiederzubekommen.', 'purpose'],
    ['Das Beet wird beschriftet', [
      'Die Kinder wollen die Pflanzen im Hochbeet mit Schildern beschriften. Zuerst vergleichen sie die jungen Blätter mit den Bildern auf den Sackerln. Dann schreibt Hedi die Namen mit wasserfestem Stift auf flache Holzstücke.',
      'Nachdem Hedi fertig ist, steckt Emil die Holzstücke neben die passenden Pflanzen. Danach zeichnet die Gruppe einen kleinen Plan des Beets.',
    ], 'Was passiert, bevor die Gruppe den Plan zeichnet?', ['Die Gruppe erntet die Pflanzen.', 'Emil steckt die Schilder neben die Pflanzen.', 'Hedi wäscht die Schrift von den Schildern.'], 1,
    'Lies im letzten Satz das Wort „Danach“. Was steht unmittelbar davor?', 'sequence'],
  ],
  4: [
    ['Unterwegs mit dem Rad', [
      'Beim nächsten Schulausflug fährt eine Gruppe mit dem Rad zum Tierpark. Die Kinder sammeln sich um neun Uhr vor der Schule. Jede Person bringt einen Helm und eine kleine Jause mit.',
      'Wer mit einem eigenen Rad kommt, prüft schon am Abend davor Licht und Bremsen. Für jedes Kind ohne eigenes Rad ist ein Leihrad reserviert.',
    ], 'Wozu dient dieser Text hauptsächlich?', ['Er erklärt, was die Kinder für den Ausflug vorbereiten sollen.', 'Er beschreibt die Tiere im Park.', 'Er erzählt von einem Ausflug im letzten Jahr.'], 0,
    'Achte auf die Informationen zur Vorbereitung, zur Uhrzeit und zur Ausrüstung.', 'purpose'],
    ['Das verschwundene Tuch', [
      'Die Kinder decken vor dem Mittagessen einen Tisch im Hof. Mira legt ein leichtes Tuch darauf und geht noch einmal ins Haus. Als sie zurückkommt, liegt das Tuch unter der Hecke.',
      'Am Zaun bewegen sich die Blätter heftig. Mira bringt das Tuch zurück und stellt eine Schüssel auf jede Ecke.',
    ], 'Warum stellt Mira die Schüsseln auf die Ecken?', ['Sie will die Schüsseln abtrocknen.', 'Sie will das Tuch gegen den Wind beschweren.', 'Sie braucht mehr Platz auf dem Tisch.'], 1,
    'Verbinde die bewegten Blätter mit dem Tuch unter der Hecke.', 'inference'],
    ['Ein Versuch mit Eis', [
      'Die Gruppe füllt zwei gleiche Schüsseln mit Wasser und stellt sie ins Gefrierfach. Am nächsten Morgen nimmt Ria die Schüsseln heraus und streut Salz auf eine der Eisflächen.',
      'Erst dann stellt sie beide Schüsseln nebeneinander ans Fenster. Dort beobachtet sie, wo zuerst Wasser sichtbar wird.',
    ], 'Was macht Ria unmittelbar vor dem Hinstellen am Fenster?', ['Sie prüft die Wassertemperatur.', 'Sie füllt das Wasser ein.', 'Sie streut Salz auf eine Eisfläche.'], 2,
    'Lies die Sätze vor „Erst dann“. Welche Handlung steht zuletzt?', 'sequence'],
    ['Ein Markt in der Aula', [
      'Am Freitag findet in der Aula ein Tauschmarkt statt. Auf dem ersten Tisch liegen Bücher, auf dem zweiten kleine Spiele. Alle Gegenstände sind beschriftet. Kinder können jeweils einen Gegenstand mitbringen.',
      'Wer nichts mitbringt, darf trotzdem stöbern. Was übrig bleibt, nehmen die Besitzerinnen und Besitzer am Ende wieder mit.',
    ], 'Was liegt auf dem zweiten Tisch?', ['Bücher', 'Kleine Spiele', 'Beschriftete Beutel'], 1,
    'Vergleiche im ersten Absatz den ersten und den zweiten Tisch.', 'detail'],
    ['Der neue Stundenplan', [
      'Rosa schickt eine kurze Nachricht an ihre Lerngruppe. Sie schreibt, dass die Gruppe diese Woche am Donnerstag statt am Mittwoch zusammenkommt. Der Raum bleibt derselbe.',
      'Am Ende bittet Rosa alle, die Änderung im Kalender einzutragen und die Mappen am Donnerstag mitzubringen.',
    ], 'Warum schickt Rosa die Nachricht?', ['Um an einen neuen Termin zu erinnern.', 'Um einen anderen Raum zu suchen.', 'Um die Gruppe aufzulösen.'], 0,
    'Überlege, welche Information für die Gruppe neu ist.', 'purpose'],
    ['Die Spur im Schulgarten', [
      'Nach dem Regen entdeckt Nuri eine Reihe kleiner Abdrücke im weichen Boden. Die Spur führt vom Zaun bis unter einen Strauch. Neben dem Strauch steckt ein sichtbarer Zweig im Boden.',
      'Während Nuri die Spur zeichnet, zieht ein Vogel den Zweig heraus und trägt ihn über den Zaun. Beim Wegfliegen stößt er mit den Füßen kurz auf den feuchten Boden.',
    ], 'Warum könnte die Spur von einem Vogel stammen?', ['Der Zaun ist aus Holz.', 'Die Spuren sind alt und kaum sichtbar.', 'Der Vogel berührt mit den Füßen den feuchten Boden.'], 2,
    'Welche Beobachtung im zweiten Absatz erklärt, wie neue Abdrücke entstehen können?', 'inference'],
    ['Zwei Ideen für den Pausenhof', [
      'Im Klassenrat sammelt die 4b Vorschläge für den Pausenhof. Tilda möchte eine Bank unter der Linde. Sie sagt, dort könnte man im Schatten lesen und reden.',
      'Niko wünscht sich ein aufgemaltes Hüpfspiel. Er zeigt auf eine freie Stelle neben der Mauer, wo vorbeigehende Kinder genug Platz haben.',
      'Die Klasse stimmt noch nicht ab. In der nächsten Pause wollen die Kinder zuerst beobachten, welche Ecken ruhig sind und wo schon viel gespielt wird.',
    ], 'Warum wartet die Klasse mit der Abstimmung?', ['Sie will zuerst prüfen, welche Plätze zu den Vorschlägen passen.', 'Sie kann sich die beiden Vorschläge nicht merken.', 'Sie muss erst Farbe für die Bank kaufen.'], 0,
    'Vergleiche, was beide Vorschläge brauchen, mit der geplanten Beobachtung im letzten Absatz.', 'inference'],
    ['Ausleihen im Spielezimmer', [
      'Im Jugendzentrum gibt es ein Regal mit Brettspielen zum Ausborgen. Wer ein Spiel mitnehmen möchte, legt die Schachtel auf den Tisch bei der Tür.',
      'Dort prüft die Betreuungsperson gemeinsam mit dem Kind, ob alle Teile da sind. Danach trägt sie das Spiel und den Rückgabetag in eine Liste ein.',
      'Fehlt bei der Rückgabe eine Figur, soll das Kind es gleich sagen. Für einige Spiele liegen Ersatzfiguren bereit.',
    ], 'Wann trägt die Betreuungsperson das Spiel in die Liste ein?', ['Noch bevor das Kind eine Schachtel auswählt.', 'Erst nachdem das Kind das Spiel zurückgebracht hat.', 'Nachdem beide geprüft haben, ob alle Teile da sind.'], 2,
    'Im zweiten Absatz verbindet „Danach“ zwei Schritte miteinander.', 'sequence'],
    ['Ein Interview in der Radwerkstatt', [
      'Lea fragt Farid für die Schülerzeitung: „Was machst du, wenn ein Rad mit einem platten Reifen kommt?“ Farid sagt: „Ich schaue zuerst, ob im Mantel etwas steckt, zum Beispiel ein spitzer Span.“',
      '„Und wenn du den Span gefunden hast?“ Farid antwortet: „Dann ziehe ich ihn heraus und suche das Loch im Schlauch. Ein neuer oder geflickter Schlauch könnte sonst gleich wieder Luft verlieren.“',
      'Lea schreibt unter das Interview: „Ich dachte immer, es genügt, das Loch zu flicken. Jetzt weiß ich, warum Farid auch den Mantel prüft.“',
    ], 'Warum sucht Farid zuerst im Mantel nach einem spitzen Gegenstand?', ['Weil er den Mantel vor dem Flicken bemalen will.', 'Weil ein steckender Span den reparierten Schlauch wieder beschädigen könnte.', 'Weil im Mantel die Größe des Reifens steht.'], 1,
    'Farid beschreibt im zweiten Absatz, was passieren könnte, wenn der Span stecken bleibt.', 'inference'],
    ['Vor dem Ausflug in die Au', [
      'Liebe Familien, am Donnerstag besucht unsere Klasse die Au. Wir treffen uns um 7:50 Uhr im Klassenzimmer und gehen gemeinsam zum Bus. Bitte gebt den Kindern eine Trinkflasche, eine Jause und eine Regenjacke mit.',
      'Am Mittwoch erfahren wir, ob wir den niedrigen Uferweg benutzen können. Wenn dort zu viel Wasser steht, nehmen wir den höher gelegenen Waldweg.',
      'Wir kehren auch bei der längeren Strecke rechtzeitig zum Unterrichtsende zurück. Kinder, die sonst in den Hort gehen, werden wie gewohnt abgeholt.',
    ], 'Welche Auskunft bekommen die Familien erst am Mittwoch?', ['Welche Kinder nach dem Ausflug in den Hort gehen.', 'Um welche Uhrzeit die Klasse in der Schule startet.', 'Ob die Klasse den Uferweg benutzen kann.'], 2,
    'Suche im zweiten Absatz die Information, die vom Wasserstand abhängt.', 'detail'],
    ['Die Kiste mit den Postkarten', [
      'Im Dachboden findet Nela eine Kiste mit Postkarten. Auf einer Vorderseite ist der Dorfplatz ohne Brunnen zu sehen. Auf der Rückseite schreibt jemand, dass bald mit dem Bau begonnen wird.',
      'Auf einer anderen Karte steht der fertige Brunnen schon vor dem Gemeindeamt. Hinter ihm ist ein kleiner Baum zu sehen, der auf dem alten Bild fehlt.',
      'Nela nimmt beide Karten mit in die Schule. Dort will sie mit den anderen Kindern herausfinden, wie sich der Platz verändert hat.',
    ], 'Wofür kann die Klasse die beiden Karten verwenden?', ['Um Veränderungen am Dorfplatz zu erkennen.', 'Um den heutigen Busfahrplan nachzuschauen.', 'Um den heutigen Wasserverbrauch des Brunnens auszurechnen.'], 0,
    'Welche Unterschiede fallen Nela auf, wenn sie die Vorderseiten der Karten vergleicht?', 'purpose'],
    ['Die probeweise Lautsprecherdurchsage', [
      'Für das Schulfest soll eine Durchsage die Besucherinnen und Besucher zum Turnsaal lotsen. Sami spricht den Text im leeren Gang zur Probe schnell hintereinander. Am anderen Ende versteht Alina nur „Beginn“ und „Treppe“.',
      'Beim zweiten Versuch macht Sami nach der Uhrzeit und nach jedem Wegstück eine kurze Pause. Alina wiederholt den ganzen Weg: geradeaus, an der Aula vorbei und die Stiege hinauf.',
      'Die beiden schreiben die Pausen mit kleinen Strichen in Samis Text. Am Festtag soll eine zweite Person unten an der Stiege den Weg zeigen.',
    ], 'Was half Alina, die Wegbeschreibung beim zweiten Versuch zu verstehen?', ['Sami änderte das Ziel der Durchsage.', 'Sami machte kurze Pausen zwischen den Informationen.', 'Alina ging näher an Sami heran.'], 1,
    'Vergleiche, wie Sami beim ersten und beim zweiten Versuch spricht.', 'inference'],
  ],
};

export const additionalReading = Object.values(texts).flatMap((rows, gradeIndex) =>
  rows.map(([title, paragraphs, question, choices, answerIndex, hint, objective], index) => {
    const grade = gradeIndex + 3;
    return {
      id: `lesen-${grade}-${String(index + 1).padStart(2, '0')}`, grade, title,
      paragraphs, question, choices, answerIndex, hint, competency: `round.reading.${objective}`,
    };
  })
);
