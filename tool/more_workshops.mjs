// Each line is a situation, the actions in order, and one plausible extra action.
// The math stories ask for actions, not a computed answer.
const sets = [
[
'Die Jause|Hol den Teller. Ein Glas steht da. Leg den Apfel auf den Teller.|Den Teller holen|Den Apfel darauflegen|Das Glas füllen',
'Im Nest|Im Nest sind 5 Eier. 2 Eier kommen dazu. Wie findest du heraus, wie viele es jetzt sind?|5 Eier hinlegen|2 Eier dazulegen|Alle Eier zählen|2 Eier wegnehmen',
'Im Hof|Nimm den Ball. Die Bank ist nass. Wirf den Ball zu Ali.|Den Ball nehmen|Den Ball werfen|Die Bank abwischen',
'Der Turm|Bau einen Turm aus 6 Steinen. Nimm dann 1 Stein weg. Wie viele bleiben?|6 Steine stapeln|1 Stein wegnehmen|Die Steine am Turm zählen|1 Stein dazulegen',
'Ein Geschenk|Hol die Schachtel. Das Band ist blau. Leg den Ring hinein.|Die Schachtel holen|Den Ring hineinlegen|Das Band schneiden',
'Das Boot|Setz 3 Tiere ins Boot. Dann steigen noch 4 Tiere ein. Wie viele sind jetzt im Boot?|3 Tiere hineinsetzen|4 Tiere dazusetzen|Alle Tiere im Boot zählen|4 Tiere herausnehmen',
'Am Fenster|Mach das Fenster auf. Daneben steht ein Topf. Wink Oma zu.|Das Fenster öffnen|Oma winken|Den Topf heben',
'Die Birnen|Auf dem Tisch liegen 8 Birnen. Tom nimmt 3. Wie viele bleiben liegen?|8 Birnen hinlegen|3 Birnen wegnehmen|Die Birnen am Tisch zählen|3 Birnen dazulegen',
'Der Schal|Zieh die Jacke an. Die Haube ist rot. Nimm dann den Schal.|Die Jacke anziehen|Den Schal nehmen|Die Haube aufsetzen',
'Im Gras|4 Käfer sitzen im Gras. 2 krabbeln weg. Wie viele sind noch da?|4 Käfer hinlegen|2 Käfer wegnehmen|Die Käfer im Gras zählen|2 Käfer dazulegen',
'Der Brief|Hol das Blatt. Auf dem Tisch liegt ein Buch. Falte das Blatt.|Das Blatt holen|Das Blatt falten|Das Buch öffnen',
'Die Muscheln|Ida hat 7 Muscheln. Sie findet noch 3. Wie viele hat sie nun?|7 Muscheln hinlegen|3 Muscheln dazulegen|Alle Muscheln zählen|3 Muscheln wegnehmen',
],
[
'Beet im Glas|Fülle Erde in ein Glas. Lege eine Bohne darauf. Gib zum Schluss ein wenig Wasser dazu.|Erde einfüllen|Die Bohne auflegen|Wasser dazugeben|Die Bohne schälen',
'Im Bus|Im Bus sitzen 12 Leute. An der Schule steigen 5 aus. Wie viele bleiben im Bus?|12 Figuren aufstellen|5 Figuren wegnehmen|Die übrigen Figuren zählen|5 Figuren dazustellen',
'Ein Lesezeichen|Schneide einen Streifen aus Papier. Male Punkte darauf und klebe zum Schluss einen Stern dazu.|Den Streifen ausschneiden|Punkte malen|Den Stern aufkleben|Das Papier falten',
'Im Park|Auf der Wiese sitzen 14 Tauben. 6 fliegen dazu. Wie viele sind es jetzt?|14 Tauben hinlegen|6 Tauben dazulegen|Alle Tauben zählen|6 Tauben wegnehmen',
'Die Puppe|Bevor du die Puppe ins Bett legst, zieh ihr den Schlafanzug an. Deck sie danach zu.|Den Schlafanzug anziehen|Die Puppe ins Bett legen|Die Puppe zudecken|Die Puppe wecken',
'Stifte im Glas|Ria hat 18 Stifte im Glas. Sie nimmt 8 heraus. Wie viele bleiben drin?|18 Stifte hineinstellen|8 Stifte herausnehmen|Die Stifte im Glas zählen|8 Stifte hineinstellen',
'Das Foto|Such ein Foto aus. Kleb es ins Heft. Schreib erst dann den Ort darunter.|Ein Foto auswählen|Das Foto einkleben|Den Ort dazuschreiben|Das Foto zerschneiden',
'Das Spiel|Zu Beginn liegen 9 Karten auf dem Tisch. Jo legt 7 dazu. Wie viele liegen nun dort?|9 Karten hinlegen|7 Karten dazulegen|Alle Karten zählen|7 Karten umdrehen',
],
[
'Ein Versuch|Bevor du den Stein ins Wasserglas legst, markiere die Wasserhöhe. Vergleiche danach die neue Höhe mit der Markierung.|Die Wasserhöhe markieren|Den Stein hineinlegen|Die Höhen vergleichen|Das Wasser ausleeren',
'Die Bücherei|Von 65 Büchern werden 20 verliehen. Wie viele bleiben in der Bücherei? Nutze eine Zeichnung.|65 Bücher darstellen|20 Bücher durchstreichen|Die übrigen Bücher zählen|20 Bücher dazumalen',
'Die Schulzeitung|Schreib zuerst die Fragen auf. Erst nach dem Gespräch verfasst du den Bericht.|Fragen sammeln|Das Gespräch führen|Den Bericht schreiben|Die Zeitung verkaufen',
'Die Laufstrecke|Vom Start bis zur Brücke sind es 300 Meter. Danach kommen noch 150 Meter bis ins Ziel. Wie lang ist der Weg?|300 Meter eintragen|150 Meter anhängen|Die ganze Länge bestimmen|150 Meter abziehen',
'Im Museum|Du brauchst vor dem Eintritt eine Karte. Wenn du drinnen bist, such den Raum mit den Fossilien.|Eine Karte holen|Das Museum betreten|Den Raum suchen|Fossilien mitnehmen',
'Für die Tombola|Es gibt 4 Schachteln mit je 10 Losen. Wie kannst du die Anzahl mit Plättchen zeigen?|4 Schachteln aufstellen|In jede 10 Plättchen legen|Alle Plättchen zählen|Nur 4 Plättchen nehmen',
'Der Kompass|Zeichne den Weg erst, wenn du Norden gefunden hast. Lege davor die Karte auf dem Boden aus.|Die Karte ausbreiten|Norden finden|Den Weg einzeichnen|Die Karte einrollen',
'Das Band|Ein Band ist 80 cm lang. Davon werden 25 cm abgeschnitten. Wie lang ist der Rest?|80 cm abmessen|25 cm abschneiden|Den Rest messen|25 cm ankleben',
],
[
'Die Umfrage|Stelle das Ergebnis als Balkenbild dar. Dafür musst du zuerst eine Frage wählen und danach die Antworten sammeln.|Eine Frage wählen|Antworten sammeln|Das Balkenbild zeichnen|Die Frage ändern',
'Eintrittskarten|24 Kinder bezahlen je 3 Euro. Die Klasse hat 90 Euro. Wie viel bleibt nach dem Kauf übrig?|24 und 3 multiplizieren|Den Preis von 90 Euro abziehen|Den Rest in Euro nennen|24 und 3 addieren',
'Der Nistkasten|Hänge den Nistkasten erst auf, wenn die Farbe trocken ist. Trage die Farbe nach dem Schleifen auf.|Das Holz schleifen|Den Kasten streichen|Den trockenen Kasten aufhängen|Den Kasten mit Wasser füllen',
'Die Radroute|Die Gruppe fährt vor der Pause 12 km und danach 8 km. Sie fährt auf demselben Weg zurück. Wie weit fährt sie insgesamt?|12 und 8 addieren|Die Summe verdoppeln|Die Strecke in km angeben|8 von 12 abziehen',
'Ein Hörspiel|Die Geräusche werden erst nach dem Sprechen eingefügt. Vor der Aufnahme verteilt ihr die Rollen.|Rollen verteilen|Die Stimmen aufnehmen|Geräusche einfügen|Eine Bühne bauen',
'Das Schulfest|120 Becher sollen gleichmäßig auf 6 Tische verteilt werden. Auf jeden Tisch kommen danach noch 2 Stück. Wie viele stehen auf jedem Tisch?|120 durch 6 teilen|Zum Ergebnis 2 dazuzählen|Die Anzahl je Tisch nennen|120 mit 6 multiplizieren',
'Die Ausstellung|Erst nach der Auswahl der Bilder könnt ihr passende Rahmen suchen. Sobald jedes Bild einen Rahmen hat, hängt ihr es auf.|Bilder auswählen|Rahmen suchen|Die Bilder aufhängen|Die Wände streichen',
'Das Beet|Das rechteckige Beet ist 7 m lang und 3 m breit. Berechne den Umfang, indem du zuerst die zwei verschiedenen Seitenlängen addierst.|7 und 3 addieren|Die Summe verdoppeln|Den Umfang in Metern angeben|7 mit 3 multiplizieren',
],
];

const words = [
 ['So-fa','Ro-bo-ter','Li-mo','Ka-me-ra','Re-gen','Pa-ket','Na-se','Ka-nu'],
 ['Was-ser-me-lo-ne','Mar-me-la-de','Schul-ta-sche','Ge-mü-se','Fe-ri-en','Ka-len-der','Ra-ke-te','A-na-nas'],
 ['Ge-birgs-bach','Was-ser-fall','Blu-men-topf','Re-gen-schirm','Feu-er-wehr','Klas-sen-zim-mer','Trau-ben-saft','Ta-schen-lam-pe'],
 ['Son-nen-blu-me','Ge-burts-tags-fest','Fahr-rad-helm','Win-ter-man-tel','Kin-der-gar-ten','Schmet-ter-ling','Zau-ber-künst-ler','Weih-nachts-baum'],
];
function shuffled(labels,index){
 const copy=[...labels];
 const shift=1+index%(copy.length-1);
 return [...copy.slice(shift),...copy.slice(0,shift)];
}
export function addWorkshops(output){
 const sample=id=>output.language.find(t=>t.id===id);
 for(const task of output.language){
   const simplify=label=>label.replace('bereitlegen','hinlegen');
   for(const tile of task.tiles) tile.label=simplify(tile.label);
   if(task.validation.sequence) task.validation.sequence=task.validation.sequence.map(simplify);
 }
 function add(base,id,grade,title,context,prompt,hint,example,sequence,tiles){
   output.language.push({...sample(base),usage:'original-native-material',id,grade,title,context,prompt,hint,example,
     tiles:tiles.map((label,i)=>({id:'tile-'+(i+1),label})),
     validation:{strategy:'exact',sequence}});
 }
 for(const [g,lines] of sets.entries()){
   for(const [i,line] of lines.entries()){
     const [title,context,...actions]=line.split('|');
     const extra=actions.pop();
     const prompt=actions.length===2?'Was machst du zuerst? Was kommt dann? Wähle zwei Karten.':'Wähle die drei passenden Schritte der Reihe nach.';
     const tiles=[...actions];
     tiles.splice((g+i*3)%4,0,extra);
     if(i%2===0) tiles.reverse();
     else [tiles[0],tiles[2]]=[tiles[2],tiles[0]];
     add('instruction-pencil', 'steps-'+(g+1)+'-'+(i+1),g+1,title,context,prompt,
       'Erzähl erst mit deinen Worten, was du tun sollst. Eine Karte brauchst du nicht.',
       'Hol das Papier. Falte es. Du holst erst das Papier und faltest es danach.',actions,tiles);
   }
   for(const [i,parts] of words[g].entries()){
     const word=parts.replaceAll('-','');
     const labels=parts.split('-');
     add('syllables-flower','build-'+(g+1)+'-'+(i+1),g+1,word+' bauen',undefined,
       'Baue das Wort „'+word+'“ aus den Silben.', 'Sprich das Wort langsam. Tippe zuerst auf die Silbe, die du am Anfang hörst.',
       'Bei „Hase“ hörst du zuerst „Ha“ und dann „se“.',labels,shuffled(labels,i));
   }
 }
}
