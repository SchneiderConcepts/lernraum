const measurement = {
  1: [
    ['Welcher Gegenstand ist üblicherweise am längsten?', ['Eine Zahnbürste', 'Ein Bett', 'Ein Radiergummi'], 1, 'Stell dir vor, du legst alle drei Gegenstände nebeneinander.', 'Ein Bleistift ist länger als ein kleines Spitzerl. Beide liegen zum Vergleichen am selben Startpunkt.'],
    ['Welcher Gegenstand wiegt üblicherweise am meisten?', ['Eine Feder', 'Ein leeres Heft', 'Ein gefüllter Schulrucksack'], 2, 'Was würdest du mit beiden Händen heben?', 'Ein Buch ist schwerer als ein Blatt Papier. Beim Wiegen senkt sich die schwerere Seite der Waage.'],
    ['Womit kannst du einen Becher Wasser abmessen?', ['Mit einem Messbecher', 'Mit einem Lineal', 'Mit einer Uhr'], 0, 'Wähle ein Gefäß, auf dem du die eingefüllte Menge ablesen kannst.', 'Mit einem Lineal misst du die Länge eines Stifts. Bei einer Flüssigkeit suchst du ein Gefäß mit Markierungen für die Menge.'],
    ['Du hast eine 2-Euro-Münze und eine 1-Euro-Münze. Wie viel Geld hast du?', ['2 Euro', '3 Euro', '4 Euro'], 1, 'Lies den Wert beider Münzen. Zähle die Werte zusammen.', 'Eine 5-Euro-Note und eine 2-Euro-Münze sind zusammen 7 Euro, weil 5 + 2 = 7.'],
    ['Die Schule beginnt um 8 Uhr. Die Jause ist um 10 Uhr. Was kommt zuerst?', ['Die Jause', 'Beides gleichzeitig', 'Der Schulbeginn'], 2, 'Zähle die Stunden von 8 bis 10 vorwärts.', 'Um 7 Uhr ist es früher als um 9 Uhr. Beim Vorwärtszählen kommt 7 zuerst.'],
  ],
  2: [
    ['Welche Einheit passt zur Länge eines Bleistifts?', ['Liter', 'Zentimeter', 'Kilogramm'], 1, 'Der Stift passt auf ein kurzes Lineal.', 'Kleine Längen wie die Breite eines Hefts messen wir in Zentimetern. Das kurze Zeichen dafür lautet cm.'],
    ['Wie viele Zentimeter sind ein Meter?', ['10 cm', '1 cm', '100 cm'], 2, 'Stell dir ein Meterband mit zehn Gruppen zu je zehn Zentimetern vor.', 'Zehn Zentimeter sind so lang wie zwei Stücke zu je fünf Zentimetern. Größere Längen kannst du genauso aus kleineren zusammensetzen.'],
    ['Eine Flasche enthält 1 Liter Wasser. Eine zweite enthält 2 Liter. Wie viel ist es zusammen?', ['3 Liter', '2 Liter', '4 Liter'], 0, 'Du kannst die Liter addieren, weil beide Angaben dieselbe Einheit haben.', 'In einem Krug sind 2 Liter, in einem zweiten 3 Liter. Zusammen sind es 5 Liter.'],
    ['Die Turnstunde beginnt um 9 Uhr und endet um 10 Uhr. Wie lange dauert sie?', ['2 Stunden', '1 Stunde', '10 Stunden'], 1, 'Zähle die Sprünge von einer vollen Stunde zur nächsten.', 'Von 7 Uhr bis 9 Uhr sind es zwei Stundensprünge: von 7 auf 8 und von 8 auf 9.'],
    ['Ein Heft kostet 65 Cent. Du zahlst mit 1 Euro. Wie viel bekommst du zurück?', ['45 Cent', '65 Cent', '35 Cent'], 2, 'Schreib einen Euro in Cent. Ergänze von 65 Cent bis dorthin.', 'Bei einem Preis von 80 Cent bekommst du von 100 Cent noch 20 Cent zurück.'],
  ],
  3: [
    ['Eine Schnur ist 2 m 40 cm lang. Wie viele Zentimeter sind das?', ['204 cm', '240 cm', '420 cm'], 1, 'Wandle die Meter zuerst in Zentimeter um. Addiere dann die restlichen Zentimeter.', '3 m 15 cm sind 300 cm + 15 cm, also 315 cm.'],
    ['Ein Sack wiegt 2 kg. Wie viele Gramm sind das?', ['200 g', '20 g', '2000 g'], 2, 'Ein Kilogramm hat 1000 Gramm. Du brauchst zwei gleich große Gruppen.', '4 kg sind viermal 1000 g, also 4000 g.'],
    ['Eine Flasche mit 1 Liter Saft wird in Becher zu je 250 ml geleert. Wie viele Becher werden voll?', ['4 Becher', '2 Becher', '5 Becher'], 0, 'Wandle zuerst den Liter in Milliliter um. Zähle in Schritten zu 250.', '500 ml füllen zwei Becher zu je 250 ml, denn 250 ml + 250 ml = 500 ml.'],
    ['Der Bus fährt um 8:45 Uhr los. Die Fahrt dauert 30 Minuten. Wann kommt er an?', ['8:55 Uhr', '9:15 Uhr', '9:30 Uhr'], 1, 'Rechne erst bis 9 Uhr. Wie viele Minuten der Fahrzeit bleiben dann übrig?', 'Von 10:50 Uhr bis 11 Uhr vergehen 10 Minuten. Weitere 5 Minuten führen zu 11:05 Uhr.'],
    ['Zwei Semmeln kosten je 80 Cent. Du zahlst mit 2 Euro. Wie viel bekommst du zurück?', ['20 Cent', '80 Cent', '40 Cent'], 2, 'Rechne zuerst den Preis beider Semmeln aus. Ergänze dann auf 200 Cent.', 'Drei Weckerl zu je 50 Cent kosten 150 Cent. Von 200 Cent bleiben 50 Cent übrig.'],
  ],
  4: [
    ['Der Wanderweg ist 3 km 250 m lang. Wie viele Meter sind das?', ['3025 m', '3250 m', '3500 m'], 1, 'Rechne die ganzen Kilometer in Meter um und addiere die übrigen Meter.', '2 km 70 m sind 2000 m + 70 m, also 2070 m.'],
    ['Eine volle Kiste wiegt 7 kg. Leer wiegt sie 750 g. Wie schwer ist der Inhalt?', ['6925 g', '6750 g', '6250 g'], 2, 'Rechne mit Gramm. Ziehe das Gewicht der leeren Kiste vom ganzen Gewicht ab.', 'Eine volle Schachtel wiegt 3000 g und leer 500 g. Der Inhalt wiegt 2500 g.'],
    ['Für vier Krüge brauchst du je 750 ml Wasser. Wie viele Liter brauchst du insgesamt?', ['3 Liter', '4 Liter', '30 Liter'], 0, 'Rechne zuerst die Gesamtmenge in Millilitern aus.', 'Für zwei Flaschen zu je 500 ml brauchst du 1000 ml. Das ist 1 Liter.'],
    ['Ein Film beginnt um 16:40 Uhr und endet um 18:05 Uhr. Wie lange dauert er?', ['1 Stunde 15 Minuten', '1 Stunde 25 Minuten', '2 Stunden 25 Minuten'], 1, 'Zerlege die Zeit in drei Abschnitte: bis 17 Uhr, bis 18 Uhr und danach.', 'Von 12:45 Uhr bis 14:10 Uhr sind es 15 Minuten bis 13 Uhr, 60 Minuten bis 14 Uhr und noch 10 Minuten.'],
    ['Drei Eintrittskarten kosten je 4 Euro 50 Cent. Du zahlst mit 20 Euro. Wie viel bekommst du zurück?', ['5 Euro 50 Cent', '7 Euro 50 Cent', '6 Euro 50 Cent'], 2, 'Rechne die ganzen Euro und die Cent getrennt zusammen. Zieh den Gesamtpreis von 20 Euro ab.', 'Zwei Karten zu je 3 Euro 50 Cent kosten 6 Euro und 100 Cent, also 7 Euro. Von 10 Euro bleiben 3 Euro.'],
  ],
};

const shapes = (...items) => ({shapes: items});
const grid = (...rows) => ({grid: rows});

const geometry = {
  1: [
    ['Welche der gezeigten Formen hat genau drei Ecken?', ['A', 'B', 'C'], 1, 'Fahre die Ränder mit dem Finger nach. Achte auf die Knicke.', 'Bei einem Rechteck wechselst du beim Nachfahren an vier Stellen die Richtung. Jede solche Stelle ist eine Ecke.', shapes('circle', 'triangle', 'square')],
    ['Welche Form hat keine Ecke?', ['A', 'B', 'C'], 2, 'Suche den Rand, den du ohne Knick nachfahren kannst.', 'Du kannst bei einer eckigen Form an jeder Ecke kurz mit dem Finger anhalten.', shapes('triangle', 'rectangle', 'circle')],
    ['Wie viele Seiten hat die gezeigte Form?', ['4', '3', '5'], 0, 'Beginne an einer Ecke und zähle jeden geraden Randabschnitt einmal.', 'Ein Dreieck hat zwischen je zwei Ecken eine Seite. Wenn du am Rand entlanggehst, zählst du drei Seiten.', shapes('square')],
    ['Welche Form kann wie ein Ball in alle Richtungen rollen?', ['Ein Würfel', 'Eine Kugel', 'Ein Baustein mit flachen Seiten'], 1, 'Stell dir vor, wie sich die Form auf einem Tisch bewegt.', 'Eine Murmel rollt auf ihrer runden Oberfläche. Eine Schachtel bleibt auf einer flachen Fläche liegen.'],
    ['Welche Form kommt als Nächstes in der Reihe?', ['Quadrat', 'Dreieck', 'Kreis'], 2, 'Suche das kurze Muster, das zweimal hintereinander vorkommt.', 'Bei Dreieck, Quadrat, Dreieck, Quadrat beginnt nach dem zweiten Quadrat das Muster wieder mit einem Dreieck.', shapes('circle', 'square', 'circle', 'square')],
  ],
  2: [
    ['Welche Figur hat vier gleich lange Seiten?', ['A', 'B', 'C'], 1, 'Vergleiche bei jeder Figur eine Seite oben mit einer Seite daneben.', 'Bei einem länglichen Rechteck sind zwei Seiten lang und zwei Seiten kurz. Prüfe immer auch zwei benachbarte Seiten.', shapes('rectangle', 'square', 'triangle')],
    ['An welche Form erinnert eine leere Schuhschachtel am ehesten?', ['An einen Kegel', 'An eine Kugel', 'An einen Quader'], 2, 'Die Schachtel hat flache, rechteckige Seitenflächen.', 'Ein dickes Buch erinnert an einen Quader. Vorn, hinten und rundherum hat es flache Flächen.'],
    ['Wie viele quadratische Flächen hat ein Spielwürfel?', ['6', '4', '8'], 0, 'Zähle oben und unten. Drehe den Würfel in Gedanken und zähle rundherum weiter.', 'An einer Schachtel kannst du drei Paare gegenüberliegender Flächen finden: oben und unten, vorn und hinten, links und rechts.'],
    ['Welchen Buchstaben kannst du in der Mitte senkrecht falten, sodass beide Hälften deckungsgleich sind?', ['F', 'H', 'L'], 1, 'Stell dir in jedem großen Druckbuchstaben eine senkrechte Faltlinie vor.', 'Bei einem großen Druckbuchstaben T liegen die linke und rechte Hälfte beim Falten genau aufeinander.'],
    ['Wie viele Ecken haben zwei Dreiecke zusammen, wenn sie sich nicht berühren?', ['4', '8', '6'], 2, 'Zähle zuerst bei einem Dreieck. Beim zweiten kommen genauso viele Ecken dazu.', 'Zwei getrennte Quadrate haben zusammen 4 + 4 Ecken.'],
  ],
  3: [
    ['Ein rechteckiges Beet ist 6 m lang und 3 m breit. Wie lang ist der Zaun rundherum?', ['12 m', '18 m', '9 m'], 1, 'Geh gedanklich alle vier Seiten ab. Lange und kurze Seiten kommen je zweimal vor.', 'Bei einem Rechteck mit 4 m Länge und 2 m Breite erhältst du 4 + 2 + 4 + 2 = 12 m Umfang.'],
    ['Eine quadratische Fliese hat eine Seitenlänge von 8 cm. Wie groß ist ihr Umfang?', ['16 cm', '24 cm', '32 cm'], 2, 'Welche Länge zählst du an jeder der vier Seiten?', 'Ein Quadrat mit 5 cm Seitenlänge hat einen Umfang von 5 + 5 + 5 + 5 = 20 cm.'],
    ['Ein Dreieck hat 4 cm, 5 cm und 6 cm lange Seiten. Wie lang ist sein Rand zusammen?', ['15 cm', '11 cm', '20 cm'], 0, 'Jede Seite zählt einmal.', 'Ein Dreieck mit 3 cm, 4 cm und 5 cm langen Seiten hat 3 + 4 + 5 = 12 cm Umfang.'],
    ['Welche Form sieht nach einer Vierteldrehung um ihre Mitte wieder genau gleich aus?', ['A', 'B', 'C'], 1, 'Stell dir vor, die obere Seite wandert nach rechts. Passt sie dort genau hin?', 'Bei einer halben Drehung tauschen bei einem Rechteck oben und unten den Platz. Eine Vierteldrehung dreht es nur halb so weit.', shapes('rectangle', 'square', 'triangle')],
    ['Wie viele rechte Winkel hat ein Rechteck?', ['2', '3', '4'], 2, 'Vergleiche jede Ecke mit der Ecke eines Blatts Papier.', 'Ein rechter Winkel sieht aus wie die Ecke eines Blatts. Mit einer Papierecke kannst du prüfen, ob ein Winkel genau passt.'],
  ],
  4: [
    ['Wie viele ganze Einheitsquadrate bedecken die Figur?', ['8', '9', '12'], 1, 'Zähle die gefüllten Quadrate in jeder Zeile und addiere.', 'Zwei Zeilen mit je vier Kästchen ergeben acht Einheitsquadrate. In einer kürzeren Zeile zählst du nur die Kästchen, die zur Figur gehören.', grid('1111', '1111', '1000')],
    ['Eine rechteckige Spielfläche ist 7 m lang und 4 m breit. Wie groß ist ihr Flächeninhalt?', ['22 m²', '11 m²', '28 m²'], 2, 'Stell dir Reihen aus Quadratmetern vor: Wie viele Reihen passen auf die Fläche und wie lang ist jede?', 'Ein Rechteck mit 3 Reihen zu je 5 Einheitsquadraten enthält 15 Einheitsquadrate.'],
    ['Ein quadratischer Garten hat 9 m Seitenlänge. Wie viele Meter Zaun umgeben ihn?', ['36 m', '81 m', '18 m'], 0, 'Für den Zaun brauchst du nur die vier Ränder.', 'Bei 3 m Seitenlänge hat ein Quadrat 12 m Umfang. Für die Fläche rechnest du 3 m mal 3 m.'],
    ['Ein Rechteck hat einen Umfang von 30 cm. Die Länge ist 9 cm. Wie breit ist es?', ['12 cm', '6 cm', '3 cm'], 1, 'Ziehe zuerst die zwei Längsseiten vom Umfang ab und teile den Rest auf zwei Seiten auf.', 'Bei 20 cm Umfang und 7 cm Länge bleiben 6 cm für beide kurzen Seiten. Eine kurze Seite misst also 3 cm.'],
    ['Zwei gleich große Platten bilden ein Rechteck. Jede Platte ist 2 m lang und 3 m breit. Wie groß ist die Fläche zusammen?', ['10 m²', '6 m²', '12 m²'], 2, 'Berechne zuerst die Fläche einer Platte. Verdopple diese Fläche.', 'Zwei Rechtecke mit je 4 m² bedecken zusammen 8 m², wenn sie sich nicht überlappen.'],
  ],
};

const table = (heading, ...rows) => ({heading, rows});
const chart = (heading, unitsPerMark, ...rows) => ({heading, unitsPerMark, rows});
const data = {
  1: [
    ['Welche Obstsorte wurde am häufigsten gewählt?', ['Banane', 'Apfel', 'Birne'], 1, 'Vergleiche die Anzahl der Kästchen in den drei Zeilen.', 'Wenn neben Rot zwei Kästchen und neben Blau drei Kästchen stehen, wurde Blau öfter gewählt.', chart('Ein Kästchen steht für eine Stimme.', 1, ['Banane', 2], ['Apfel', 5], ['Birne', 3])],
    ['Wie viele Stimmen bekam der Hund?', ['2', '3', '4'], 2, 'Finde die Zeile mit Hund und zähle ihre Kästchen.', 'Zwei Kästchen neben Katze bedeuten zwei Stimmen für Katze.', chart('Ein Kästchen steht für eine Stimme.', 1, ['Katze', 3], ['Hund', 4], ['Hase', 2])],
    ['In welcher Zeile stehen die wenigsten Kästchen?', ['Gelb', 'Grün', 'Blau'], 0, 'Suche die kürzeste Reihe.', 'Bei zwei Zeilen mit drei und fünf Kästchen ist die Zeile mit drei Kästchen kürzer.', chart('Lieblingsfarben', 1, ['Gelb', 1], ['Grün', 5], ['Blau', 3])],
    ['Welche beiden Gruppen haben gleich viele Kinder?', ['Malen und Tanzen', 'Malen und Lesen', 'Tanzen und Lesen'], 1, 'Vergleiche die Längen der Reihen oder zähle ihre Kästchen.', 'Zwei Reihen mit je vier Kästchen stehen für dieselbe Anzahl.', chart('Ein Kästchen steht für ein Kind.', 1, ['Malen', 3], ['Tanzen', 5], ['Lesen', 3])],
    ['Wie viele rote und gelbe Blumen sind es zusammen?', ['3', '4', '5'], 2, 'Zähle zuerst die rote Zeile und zähle dann mit der gelben weiter.', 'Eine Reihe mit zwei und eine mit vier Kästchen ergeben zusammen sechs Kästchen.', chart('Ein Kästchen steht für eine Blume.', 1, ['Rot', 2], ['Gelb', 3])],
  ],
  2: [
    ['Wie viele Kinder kamen zu Fuß?', ['4', '8', '6'], 1, 'Suche in der Tabelle die Zeile „Zu Fuß“. Lies die Zahl daneben.', 'Bei „Zug | 3“ zeigt die Zahl, dass drei Kinder mit dem Zug kamen.', table('Schulweg der Kinder', ['Rad', 4], ['Zu Fuß', 8], ['Bus', 6])],
    ['Wie viele Bücher wurden am Dienstag und Mittwoch zusammen ausgeborgt?', ['9', '15', '13'], 2, 'Lies nur die beiden Tage ab und addiere ihre Zahlen.', 'Bei drei Büchern am Donnerstag und vier am Freitag sind es zusammen sieben Bücher.', table('Ausgeborgte Bücher', ['Montag', 9], ['Dienstag', 8], ['Mittwoch', 5])],
    ['Wie viele Äpfel liegen mehr im Korb als Birnen?', ['4', '16', '6'], 0, 'Vergleiche 10 und 6. Wie viele fehlen von 6 bis 10?', 'Wenn 8 Zwetschken und 3 Marillen im Korb liegen, sind es 5 Zwetschken mehr.', table('Obst im Korb', ['Äpfel', 10], ['Birnen', 6], ['Marillen', 4])],
    ['Für welches Spiel wurden gleich viele Stimmen abgegeben wie für Memory?', ['Domino', 'Puzzle', 'Würfelspiel'], 1, 'Lies die Zahl neben Memory ab und suche dieselbe Zahl nochmals.', 'Zwei Einträge mit der Zahl 3 stehen für gleich viele Stimmen.', table('Stimmen für Spiele', ['Memory', 9], ['Domino', 6], ['Puzzle', 9], ['Würfelspiel', 7])],
    ['Wie viele Teammitglieder tragen insgesamt ein rotes oder grünes Leiberl?', ['7', '9', '16'], 2, 'Addiere die Zeilen Rot und Grün. Blau gehört hier nicht dazu.', 'Bei zwei roten und fünf grünen Leiberln sind es sieben zusammen.', table('Leiberl im Team', ['Rot', 7], ['Grün', 9], ['Blau', 5])],
  ],
  3: [
    ['Wie viele Kinder wählten den Fuchs?', ['6', '12', '14'], 1, 'In der Fuchszeile steht jedes Kästchen für zwei Kinder.', 'Drei Kästchen zu je zwei Kindern stehen für sechs Kinder.', chart('Ein Kästchen steht für 2 Kinder.', 2, ['Dachs', 4], ['Fuchs', 6], ['Igel', 7])],
    ['Wie viele Hefte wurden am zweiten Tag verkauft?', ['4', '20', '25'], 2, 'Zähle die Kästchen in der zweiten Zeile. Multipliziere mit fünf.', 'Vier Kästchen zu je fünf Heften zeigen 20 Hefte.', chart('Ein Kästchen steht für 5 Hefte.', 5, ['Erster Tag', 4], ['Zweiter Tag', 5], ['Dritter Tag', 3])],
    ['Wie viele Karten wurden am Montag mehr geschrieben als am Freitag?', ['8', '4', '24'], 0, 'Vergleiche die Kästchen der beiden Tage. Rechne den Unterschied in Karten um.', 'Ein Unterschied von drei Kästchen zu je zwei Karten bedeutet sechs Karten Unterschied.', chart('Ein Kästchen steht für 2 Karten.', 2, ['Montag', 8], ['Mittwoch', 6], ['Freitag', 4])],
    ['Wie viele Flaschen wurden in beiden Gruppen zusammen gesammelt?', ['8', '40', '45'], 1, 'Zähle beide Reihen zusammen und beachte den Wert eines Kästchens.', 'Bei sechs Kästchen zu je fünf Flaschen sind es insgesamt 30 Flaschen.', chart('Ein Kästchen steht für 5 Flaschen.', 5, ['Gruppe A', 5], ['Gruppe B', 3])],
    ['Welches Ziel wurde von genau 15 Kindern gewählt?', ['Museum', 'Burg', 'Tierpark'], 2, 'Überleg, wie viele Kästchen du für 15 Kinder brauchst.', 'Bei fünf Kindern pro Kästchen sehen 20 Stimmen wie vier Kästchen aus.', chart('Ein Kästchen steht für 5 Kinder.', 5, ['Museum', 2], ['Burg', 5], ['Tierpark', 3])],
  ],
  4: [
    ['Wie viele Bücher wurden in beiden Monaten zusammen ausgeborgt?', ['40', '110', '70'], 1, 'Zähle die Kästchen beider Monate zusammen und rechne in Bücher um.', 'Vier Kästchen zu je zehn Büchern stehen für 40 Bücher.', chart('Ein Kästchen steht für 10 Bücher.', 10, ['April', 4], ['Mai', 7])],
    ['Um wie viele Packungen ist die Sammlung von März auf April gewachsen?', ['40', '75', '25'], 2, 'Ziehe die Zahl für März von der Zahl für April ab.', 'Wenn aus 30 Packungen 42 werden, wächst die Sammlung um 12 Packungen.', table('Gesammelte Packungen', ['Februar', 35], ['März', 40], ['April', 65])],
    ['An drei Tagen wurden 20, 40 und 60 Kärtchen hergestellt. Wie viele wären es pro Tag, wenn sie gleichmäßig auf die Tage verteilt wären?', ['40', '30', '60'], 0, 'Fasse alle Kärtchen zusammen und teile sie auf die drei Tage auf.', '5, 10 und 15 ergeben zusammen 30. Gleich verteilt auf drei Tage sind es 10 pro Tag.'],
    ['Wie viele Stempel fehlen der Gruppe insgesamt noch zu ihrem Ziel von 100?', ['13', '15', '85'], 1, 'Rechne den Wert aller Kästchen aus und ergänze bis zum Ziel.', 'Wenn 65 Stempel gesammelt wurden, fehlen noch 35 bis 100.', chart('Ein Kästchen steht für 5 Stempel.', 5, ['Erste Woche', 8], ['Zweite Woche', 9])],
    ['Ein Fünftel der gesammelten Bücher wird verschenkt. Wie viele Bücher sind das?', ['25', '30', '20'], 2, 'Addiere die Bücher aus allen drei Zeilen. Teile die Summe durch fünf.', 'Ein Fünftel von 60 sind 12, weil 60 in fünf gleich große Gruppen zu je 12 passt.', table('Gesammelte Bücher nach Art', ['Sachbücher', 30], ['Comics', 45], ['Geschichten', 25])],
  ],
};

export const mathTopicLabels = {
  'round.math.measurement': 'Größen messen und vergleichen',
  'round.math.geometry': 'Formen und geometrische Größen untersuchen',
  'round.math.data': 'Daten lesen und auswerten',
};

// Each round uses every answer position. The orders vary across rounds and tasks.
const answerPositions = {
  measurement: [[2, 0, 1, 0, 1], [1, 0, 0, 2, 1], [0, 2, 1, 1, 2], [2, 1, 0, 1, 0]],
  geometry: [[0, 2, 2, 1, 1], [2, 1, 2, 0, 1], [0, 1, 1, 2, 0], [1, 2, 0, 0, 2]],
  data: [[1, 0, 1, 2, 0], [2, 1, 0, 2, 1], [0, 2, 1, 0, 2], [1, 0, 2, 1, 2]],
};

export const mathTopicTasks = Object.entries({measurement, geometry, data}).flatMap(([topic, grades]) =>
  Object.entries(grades).flatMap(([grade, rows]) =>
    rows.map(([question, options, correctOption, hint, example, display], index) => {
      const answerIndex = answerPositions[topic][Number(grade) - 1][index];
      const figureChoices = display?.shapes && options.every((option) => /^[A-C]$/.test(option));
      const choices = [...options];
      if (figureChoices) {
        const figures = [...display.shapes];
        const [correctFigure] = figures.splice(correctOption, 1);
        figures.splice(answerIndex, 0, correctFigure);
        display = shapes(...figures);
      } else {
        const [correctAnswer] = choices.splice(correctOption, 1);
        if ((index + Number(grade)) % 2 === 0) choices.reverse();
        choices.splice(answerIndex, 0, correctAnswer);
      }
      return {
        id: `${topic}-${grade}-${String(index + 1).padStart(2, '0')}`,
        grade: Number(grade),
        competency: `round.math.${topic}`,
        topic, question, choices, answerIndex, hint, example, display,
      };
    }),
  ),
);
