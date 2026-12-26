part of 'math_guide.dart';

const _earlyGuides = <(String, int), MathGuide>{
  ("M1.01", 2): MathGuide(
    "Bis zehn bündeln",
    "Ein Feld für zehn Stifte. Oben sind fünf Plätze belegt und darunter vier.",
    GuideFigure.frame,
    [9, 10, 5],
    [],
  ),
  ("M1.01", 3): MathGuide(
    "Paare bilden",
    "Drei Knöpfe liegen über einer Reihe aus vier Steinen. Die Reihen beginnen an derselben Stelle.",
    GuideFigure.rows,
    [3, 4],
    [
      ["Knöpfe", "Steine"],
    ],
  ),
  ("M1.02", 0): MathGuide(
    "Striche sammeln",
    "Eine Reihe mit vier Punkten für die Nüsse. Lege für jeden Punkt eine Strichmarke an.",
    GuideFigure.dots,
    [4],
    [
      ["Nüsse", "Striche?"],
    ],
  ),
  ("M1.02", 1): MathGuide(
    "Sortieren",
    "Drei Tierkarten in dieser Reihenfolge. Hund, Hund, Katze. Lege gleiche Tiere zueinander.",
    GuideFigure.animals,
    [],
    [
      ["Hund", "Hund", "Katze"],
    ],
  ),
  ("M1.02", 2): MathGuide(
    "Einen Strich dazumalen",
    "Für den ersten Apfel steht ein Punkt links. Für den neuen Apfel kommt ein weiterer Punkt hinzu.",
    GuideFigure.join,
    [1, 1],
    [
      ["Apfel", "noch ein Apfel"],
    ],
  ),
  ("M1.02", 3): MathGuide(
    "Was gehört zusammen?",
    "Ein rot gestreifter und ein blau gepunkteter Stift liegen oben. Darunter liegt ein weiterer rot gestreifter Stift.",
    GuideFigure.pens,
    [],
    [],
  ),
  ("M1.03", 1): MathGuide(
    "Zurückgehen",
    "Fünf Felder für fünf Schritte zurück. Die ersten drei Schritte bis zur Zehn sind markiert.",
    GuideFigure.frame,
    [3, 5],
    [
      ["13", "10", "?"],
    ],
  ),
  ("M1.03", 2): MathGuide(
    "Eins dazu",
    "Drei Punkte für die ausgestreckten Finger, daneben ein weiterer Punkt.",
    GuideFigure.join,
    [3, 1],
    [],
  ),
  ("M1.03", 3): MathGuide(
    "Eins weg",
    "Fünf Punkte für die Finger. Der letzte ist durchgestrichen.",
    GuideFigure.take,
    [5, 1],
    [],
  ),
  ("M1.04", 0): MathGuide(
    "Vorwärts hüpfen",
    "Drei gleich große Sprünge von der Zwei zur Vier, zur Sechs und weiter zu einer leeren Stelle.",
    GuideFigure.jumps,
    [4],
    [
      ["2", "4", "6", "?"],
    ],
  ),
  ("M1.04", 1): MathGuide(
    "Rückwärts zählen",
    "Die Zahlen zwanzig, fünfzehn und zehn folgen in gleichen Abständen aufeinander.",
    GuideFigure.jumps,
    [3],
    [
      ["20", "15", "10"],
    ],
  ),
  ("M1.04", 2): MathGuide(
    "Zwei Schritte vor",
    "Der Start ist bei eins. Die nächste Markierung ist bei zwei und das Ziel bei drei.",
    GuideFigure.jumps,
    [3, 2],
    [
      ["1", "2", "3"],
    ],
  ),
  ("M1.04", 3): MathGuide(
    "Ein Schritt zurück",
    "Auf der Linie liegen Punkte in gleichen Abständen. Der erste steht für fünf und der zweite für vier.",
    GuideFigure.jumps,
    [3],
    [
      ["5", "4", "?"],
    ],
  ),
  ("M1.05", 0): MathGuide(
    "Mehr bekommen",
    "Eine Gruppe mit vier Punkten für die Äpfel. Zwei weitere kommen dazu.",
    GuideFigure.join,
    [4, 2],
    [
      ["am Anfang", "dazu"],
    ],
  ),
  ("M1.05", 1): MathGuide(
    "Weniger werden",
    "Neun Punkte sind aufgereiht. Bei den letzten drei zeigt ein Strich, welche Klötze weggeräumt werden.",
    GuideFigure.take,
    [9, 3],
    [],
  ),
  ("M1.05", 2): MathGuide(
    "Etwas kommt dazu",
    "Ein Punkt steht für den Vogel auf dem Ast, ein anderer für den ankommenden Vogel.",
    GuideFigure.join,
    [1, 1],
    [
      ["auf dem Ast", "kommt dazu"],
    ],
  ),
  ("M1.05", 3): MathGuide(
    "Etwas geht weg",
    "Von den beiden Punkten für die Enten ist der letzte durchgestrichen.",
    GuideFigure.take,
    [2, 1],
    [
      ["im Teich", "steigt heraus"],
    ],
  ),
  ("M1.06", 0): MathGuide(
    "Längen legen",
    "Unter einem Band liegen gleiche Klötze ohne Lücke. Sie beginnen und enden genau am Rand des Bandes.",
    GuideFigure.strips,
    [6, 6],
    [],
  ),
  ("M1.06", 1): MathGuide(
    "Schwer oder leicht",
    "Die Schritte auf den Karten lauten leerer Korb, Bücher hineinlegen, Anzeige der Waage prüfen.",
    GuideFigure.baskets,
    [],
    [
      ["leerer Korb", "Bücher hinein", "Waage?"],
    ],
  ),
  ("M1.06", 2): MathGuide(
    "Gefäße füllen",
    "Ein kleiner Becher mit Wasser und ein großer leerer Krug zum Eingießen.",
    GuideFigure.pour,
    [1],
    [
      ["Becher", "Krug"],
    ],
  ),
  ("M1.06", 3): MathGuide(
    "Am selben Punkt starten",
    "Beide Streifen beginnen an derselben Linie. Der obere endet früher als der untere.",
    GuideFigure.strips,
    [5, 7],
    [],
  ),
  ("M1.06", 4): MathGuide(
    "Eine Waage beobachten",
    "Die leere Balkenwaage ist im Gleichgewicht. Stell dir vor, links kommt der Stein dazu und rechts die Feder.",
    GuideFigure.balance,
    [],
    [
      ["Stein", "Feder"],
    ],
  ),
  ("M1.06", 5): MathGuide(
    "Was passt hinein?",
    "Ein leeres Gefäß mit einer Skala und einer Markierung am oberen Rand.",
    GuideFigure.vessel,
    [0],
    [
      ["Flasche", "Wasser", "?"],
    ],
  ),
  ("M1.07", 2): MathGuide(
    "Geld zurück",
    "Eine Strecke beginnt bei sechs Cent und endet bei zehn Cent. Zähle die Schritte zwischen den Marken.",
    GuideFigure.ticks,
    [4, 0],
    [
      ["6 Cent", "?", "10 Cent"],
    ],
  ),
  ("M1.07", 3): MathGuide(
    "Zeiger unterscheiden",
    "Zwei Zeiger gehen vom selben Punkt aus. Einer reicht bis an den Rand, der andere endet davor.",
    GuideFigure.hands,
    [],
    [],
  ),
  ("M1.07", 4): MathGuide(
    "Einen Euro dazulegen",
    "Eine Münze ist links, eine weitere rechts. Jede ist einen Euro wert.",
    GuideFigure.join,
    [1, 1],
    [
      ["1 €", "1 €"],
    ],
  ),
  ("M1.07", 5): MathGuide(
    "Den Rest finden",
    "Drei gleich große Centstücke, die letzten beiden sind zum Abgeben durchgestrichen.",
    GuideFigure.take,
    [3, 2],
    [],
  ),
  ("M1.08", 0): MathGuide(
    "Links und rechts",
    "Drei Karten von links nach rechts. Stein, Buch, Stift.",
    GuideFigure.objects,
    [0],
    [
      ["Stein", "Buch", "Stift"],
    ],
  ),
  ("M1.08", 1): MathGuide(
    "Einen Weg gehen",
    "Ein ausgefüllter Punkt liegt unten, ein offener genau darüber. Die Figur geht vom unteren zum oberen Punkt.",
    GuideFigure.up,
    [],
    [],
  ),
  ("M1.08", 2): MathGuide(
    "Die Mitte finden",
    "Drei Karten von links nach rechts. Buch, Stift, Stein.",
    GuideFigure.objects,
    [1],
    [
      ["Buch", "Stift", "Stein"],
    ],
  ),
  ("M1.08", 3): MathGuide(
    "Einen Weg beginnen",
    "Der Startpunkt liegt unten auf dem Blatt und das Ziel am oberen Rand.",
    GuideFigure.up,
    [],
    [
      ["Start unten", "Ziel oben"],
    ],
  ),
  ("M1.09", 0): MathGuide(
    "Ecken ertasten",
    "Eine quadratische Form. Beginne beim Punkt am oberen Rand und folge dem Rand bis zum Start.",
    GuideFigure.square,
    [1],
    [],
  ),
  ("M1.09", 1): MathGuide(
    "Abdruck machen",
    "Eine Dose mit rundem Boden steht auf einem Blatt. Die Kante des Bodens liegt auf dem Papier.",
    GuideFigure.cylinder,
    [],
    [],
  ),
  ("M1.09", 2): MathGuide(
    "Eine Ecke finden",
    "Der Weg führt erst an der oberen Seite des Blattes entlang und dann an einer weiteren Seite.",
    GuideFigure.square,
    [2],
    [],
  ),
  ("M1.09", 3): MathGuide(
    "Rollen oder stellen",
    "Ein Würfel und ein Ball liegen auf derselben ebenen Fläche.",
    GuideFigure.roll,
    [],
    [],
  ),
  ("M1.10", 0): MathGuide(
    "Falten",
    "Ein Blatt mit einem senkrechten Falz. Ein Punkt sitzt direkt neben dem Falz.",
    GuideFigure.mirror,
    [0],
    [],
  ),
  ("M1.10", 1): MathGuide(
    "Abstand zählen",
    "Eine senkrechte Spiegellinie mit Kästchen auf beiden Seiten. Ein Stein liegt im zweiten Feld links der Linie.",
    GuideFigure.mirror,
    [2],
    [],
  ),
  ("M1.10", 2): MathGuide(
    "Hälften zusammenlegen",
    "Ein halbes Herz ist auf einem gefalteten Blatt gezeichnet. Beide Enden der gezeichneten Linie berühren den Falz.",
    GuideFigure.heart,
    [],
    [],
  ),
  ("M1.10", 3): MathGuide(
    "Die andere Seite suchen",
    "Auf der einen Seite einer senkrechten Linie liegt ein Knopf, die andere Seite ist frei.",
    GuideFigure.mirror,
    [3],
    [],
  ),
  ("M2.01", 1): MathGuide(
    "Stellen vergleichen",
    "In den Spalten Hunderter, Zehner und Einer stehen oben zwei, vier, eins und darunter zwei, eins, vier.",
    GuideFigure.cards,
    [],
    [
      ["H", "Z", "E"],
      ["2", "4", "1"],
      ["2", "1", "4"],
    ],
  ),
  ("M2.02", 1): MathGuide(
    "Zeichen lesen",
    "Vier Sterne nebeneinander. Jeder steht für drei gelesene Seiten.",
    GuideFigure.stars,
    [4],
    [
      ["1 Stern", "3 Seiten"],
    ],
  ),
  ("M2.03", 0): MathGuide(
    "Zehner auffüllen",
    "Drei volle Zehnerreihen und eine Reihe mit sechs belegten und vier leeren Feldern.",
    GuideFigure.frame,
    [36, 40, 10],
    [
      ["36", "bis zum Zehner", "noch weiter"],
    ],
  ),
  ("M2.03", 1): MathGuide(
    "Beim Abziehen ausgleichen",
    "Zwei Rechnungen mit derselben Startzahl. Einmal werden neunzehn abgezogen und einmal zwanzig.",
    GuideFigure.cards,
    [],
    [
      ["62 − 19"],
      ["62 − 20", "42"],
      ["Ausgleich", "?"],
    ],
  ),
  ("M2.03", 3): MathGuide(
    "Gerecht teilen",
    "Vier Schalen. In jeder Schale liegen zwei Reihen zu je drei Steinen.",
    GuideFigure.groups,
    [4, 6],
    [],
  ),
  ("M2.04", 0): MathGuide(
    "Schritte einzeichnen",
    "Gleich lange Bögen verbinden die Zahlen dreiundzwanzig, achtundzwanzig und dreiunddreißig.",
    GuideFigure.jumps,
    [3],
    [
      ["23", "28", "33"],
    ],
  ),
  ("M2.04", 1): MathGuide(
    "Rückwärts prüfen",
    "Die Folge ist umgedreht. Sie beginnt bei siebenundsiebzig, führt über vierundachtzig und endet bei einundneunzig.",
    GuideFigure.jumps,
    [3],
    [
      ["77", "84", "91"],
    ],
  ),
  ("M2.05", 0): MathGuide(
    "Gleich große Gruppen",
    "Zwei getrennte Kreise mit jeweils fünf Punkten.",
    GuideFigure.groups,
    [2, 5],
    [],
  ),
  ("M2.05", 2): MathGuide(
    "Paare legen",
    "Auf einem Teller liegen zwei Nüsse und auf dem zweiten Teller ebenso viele.",
    GuideFigure.groups,
    [2, 2],
    [],
  ),
  ("M2.05", 3): MathGuide(
    "Gleiche Reihen legen",
    "In jeder Reihe liegen drei Knöpfe. Unter jedem Knopf der ersten Reihe liegt ein Knopf der nächsten Reihe.",
    GuideFigure.rows,
    [3, 3],
    [],
  ),
  ("M2.06", 0): MathGuide(
    "Streifen messen",
    "Drei Streifen, jeder in zehn gleich lange Abschnitte geteilt. Ein Abschnitt entspricht einem Zentimeter.",
    GuideFigure.grid,
    [10, 3],
    [
      ["1 Streifen", "1 dm"],
    ],
  ),
  ("M2.06", 1): MathGuide(
    "Auf der Waage",
    "Ein Streifen mit zehn Feldern zu je zehn Dekagramm. Sieben davon sind markiert.",
    GuideFigure.frame,
    [7, 10],
    [
      ["70 dag", "?", "100 dag"],
    ],
  ),
  ("M2.06", 2): MathGuide(
    "Euro wechseln",
    "Für einen Euro erhältst du hundert Cent. Dazu kommen zwei Münzen zu je zwanzig Cent.",
    GuideFigure.cards,
    [],
    [
      ["1 €", "100 Cent"],
      ["dazu", "20 Cent", "20 Cent"],
    ],
  ),
  ("M2.06", 3): MathGuide(
    "Zeit vergleichen",
    "Sechs Felder zu je zehn Sekunden. Vier davon sind schon markiert.",
    GuideFigure.frame,
    [4, 6],
    [
      ["40 s", "?", "60 s"],
    ],
  ),
  ("M2.07", 0): MathGuide(
    "Eine Uhr falten",
    "Eine senkrechte und eine waagrechte Linie teilen die Uhr durch den Mittelpunkt in gleich große Abschnitte.",
    GuideFigure.quarters,
    [],
    [
      ["1 Runde", "60 min"],
    ],
  ),
  ("M2.07", 1): MathGuide(
    "Bis zur vollen Stunde",
    "Der lange Zeiger steht bei der Neun. Die langen Striche bis zur Zwölf liegen jeweils fünf Minuten auseinander.",
    GuideFigure.dial,
    [45],
    [
      ["3 Uhr 45", "4 Uhr"],
    ],
  ),
  ("M2.08", 0): MathGuide(
    "Fläche und Kante",
    "Der Würfel steht auf einem Blatt. Die Grundfläche hat dieselbe Form wie die vordere Fläche.",
    GuideFigure.cube,
    [],
    [],
  ),
  ("M2.08", 1): MathGuide(
    "Körper drehen",
    "Am Quader sind die Vorderseite, die rechte Seite und die Oberseite zu sehen. Fahre ihren Rändern nach.",
    GuideFigure.cube,
    [1],
    [
      ["Fläche", "Kante", "Ecke"],
    ],
  ),
  ("M2.09", 0): MathGuide(
    "Zwischenräume zählen",
    "Ein Teil des Lineals mit Marken bei drei, vier, fünf, sechs und sieben Zentimetern.",
    GuideFigure.ticks,
    [4, 0],
    [
      ["3 cm", "?", "7 cm"],
    ],
  ),
  ("M2.09", 1): MathGuide(
    "Vom Start aus rechnen",
    "Die erste Marke steht bei vier Zentimetern. Zähle auf dem Lineal fünf Abschnitte weiter.",
    GuideFigure.ticks,
    [5, 0],
    [
      ["4 cm", "5 cm weiter", "?"],
    ],
  ),
  ("M2.10", 0): MathGuide(
    "Baustein suchen",
    "Stern, Kreis, Stern, Kreis, Stern, Kreis. Suche den kürzesten Abschnitt, der sich wiederholt.",
    GuideFigure.pattern,
    [0],
    [],
  ),
  ("M2.10", 1): MathGuide(
    "Lücke ergänzen",
    "Die Perlen sind groß, klein, klein, groß, klein, klein. Beginne links zu zählen.",
    GuideFigure.pattern,
    [1],
    [],
  ),
  ("M2.10", 2): MathGuide(
    "Ein Muster hören",
    "Die erste und die zweite Zeile lauten jeweils Klatsch, Stampf. Dann beginnt die nächste Zeile.",
    GuideFigure.cards,
    [],
    [
      ["Klatsch", "Stampf"],
      ["Klatsch", "Stampf"],
      ["?"],
    ],
  ),
  ("M2.10", 3): MathGuide(
    "Ein Paar wiederholen",
    "Die erste Reihe beginnt mit einem Stein und endet mit einem Blatt. Die zweite beginnt wieder mit einem Stein.",
    GuideFigure.cards,
    [],
    [
      ["Stein", "Blatt"],
      ["Stein", "?"],
    ],
  ),
};
