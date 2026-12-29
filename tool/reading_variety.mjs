// Six short texts per grade. Each row gives the supported answer first.
const texts = [
[
'Der Hut|Max hat Mut. Er setzt den Hut auf den Hund.|Wer trägt den Hut?|Der Hund|Max|Der Hase|detail',
'Im Bad|Mia badet. Dann zieht sie den Bademantel an.|Was macht Mia zuerst?|Sie badet.|Sie zieht sich an.|Sie schläft.|sequence',
'Das Eis|Die Sonne ist heiß. Das Eis tropft auf Tims Hand.|Was passiert mit dem Eis?|Es schmilzt.|Es wächst.|Es wird hart.|inference',
'Die Maus|Eine Maus läuft los. Sie huscht in ein Loch.|Wohin läuft die Maus?|In ein Loch|In ein Boot|Auf das Sofa|detail',
'Das Licht|Es ist dunkel. Lea macht Licht. Jetzt kann sie lesen.|Wozu braucht Lea Licht?|Zum Lesen|Zum Schlafen|Zum Singen|purpose',
'Das Bild|Oma malt ein Haus. Dann malt sie eine rote Tür.|Was malt Oma zuletzt?|Eine Tür|Eine Blume|Ein Haus|sequence',
],[
'Die Spur|Im Schnee sind kleine Abdrücke. Am Ende der Spur sitzt eine Katze. Ihre Pfoten passen genau in die Abdrücke.|Wer hat wohl die Spur gemacht?|Die Katze|Ein Kind|Ein Pferd|inference',
'Die Trommel|Lio spannt Papier über eine Dose. Er befestigt es mit einem Band. Nun trommelt er mit den Fingern.|Was macht Lio direkt vor dem Trommeln?|Er befestigt das Papier.|Er spannt das Papier.|Er öffnet die Dose.|sequence',
'Der Markt|Beim Stand mit den Äpfeln wartet Papa. Nina holt am Stand daneben zwei Weckerl.|Wo wartet Papa?|Bei den Äpfeln|Beim Brot|Am Brunnen|detail',
'Der Zettel|An der Tür hängt ein Zettel. Bitte leise sein, die Babys schlafen.|Wozu ist der Zettel da?|Damit die Babys weiterschlafen können.|Damit Besuch klingelt.|Damit die Tür offen bleibt.|purpose',
'Die Pfütze|Am Morgen spiegelt sich ein Baum in der Pfütze. Ein Stein fällt hinein. Auf einmal wackelt das Bild.|Was bewegt sich durch den Stein?|Das Wasser|Der Baum|Der Weg|inference',
'Die Höhle|Tara legt eine Decke über zwei Sessel. Sie kriecht mit einer Lampe darunter. Zum Schluss holt sie ein Buch.|Was holt Tara zuletzt?|Ein Buch|Eine Decke|Eine Lampe|sequence',
],[
'Die Rückgabe|Die Bücherei ist schon geschlossen. Neben dem Eingang steht eine blaue Box. Auf dem Deckel steht, dass man auch nach dem Zusperren Bücher einwerfen darf.|Wozu dient die Box?|Zur Rückgabe außerhalb der Öffnungszeiten|Zum Verkauf alter Bücher|Zur Bestellung neuer Bücher|purpose',
'Der Versuch|Jana wiegt einen trockenen Schwamm. Danach taucht sie ihn in Wasser und wiegt ihn erneut. Jetzt zeigt die Waage mehr an.|Warum ist der Schwamm schwerer?|Er hat Wasser aufgenommen.|Er hat Wasser verloren.|Er ist getrocknet.|inference',
'Die Bühne|Zuerst stellen wir die Kulissen auf. Bevor die Gäste eintreffen, prüfen wir danach die Lampen. Sobald alle sitzen, geht der Vorhang auf.|Was passiert direkt nach dem Aufstellen der Kulissen?|Wir prüfen die Lampen.|Die Gäste setzen sich.|Der Vorhang geht auf.|sequence',
'Der Plan|Im Erdgeschoß gibt es eine Garderobe. Im ersten Stock zeigt das Museum Fossilien. Noch ein Stockwerk höher stehen Modelle von Raketen.|Wo sind die Fossilien?|Im ersten Stock|Im Erdgeschoß|Im zweiten Stock|detail',
'Der Drachen|Gestern tanzte der Drachen hoch über der Wiese. Heute hängen sogar die Fahnen schlaff herunter. Trotz langer Anläufe hebt der Drachen kaum ab.|Was fehlt heute wahrscheinlich?|Wind|Sonnenlicht|Platz zum Laufen|inference',
'Die Schilder|Jede Gruppe hat eine andere Farbe. An jeder Weggabelung hängt für jede Gruppe ein Pfeil in ihrer Farbe. Alle Wege enden am See.|Wobei helfen die Farben?|Den eigenen Weg zu finden|Die Entfernung zu messen|Die Tiefe des Sees zu erkennen|purpose',
],[
'Der Fahrplan|Die Fähre legt normalerweise um acht Uhr ab. Wegen der Bauarbeiten am Steg fährt sie diese Woche erst um halb neun. Die Rückfahrt bleibt unverändert um zwölf Uhr.|Wann startet die Hinfahrt in dieser Woche?|Um halb neun|Um acht Uhr|Um zwölf Uhr|detail',
'Der Vergleich|Zwei gleich große Eiswürfel liegen auf demselben Tisch. Einer ist in Wolle gewickelt. Nach einer Stunde ist von ihm mehr übrig als von dem anderen.|Welche Vermutung passt zur Beobachtung?|Die Wolle verlangsamt das Schmelzen.|Die Wolle lässt das Eis schneller schmelzen.|Beide Würfel schmelzen gleich schnell.|inference',
'Die Zeitung|Nach dem Interview sortiert Noor ihre Notizen und schreibt den Artikel. Bevor er gedruckt wird, lässt sie die interviewte Person die wörtlichen Zitate prüfen.|Was geschieht zwischen Schreiben und Drucken?|Die Zitate werden geprüft.|Noor führt das Interview.|Noor sortiert ihre Notizen.|sequence',
'Das Archiv|Die Klasse sammelt alte Fotos der Umgebung. Auf die Rückseite schreibt sie jeweils Aufnahmejahr und Ort. So können spätere Klassen dieselben Plätze wiederfinden und Veränderungen verfolgen.|Wozu dienen die beiden Angaben zusammen?|Um Bilder zeitlich und örtlich einzuordnen|Um den Preis der Fotos zu bestimmen|Um die Fotografierenden zu erkennen|purpose',
'Die Probe|Beim ersten Durchgang verstehen die Kinder in der letzten Reihe fast kein Wort. Beim zweiten Durchgang sprechen die Darsteller gleich laut, aber die Begleitmusik ist leiser. Nun ist der Text bis hinten verständlich.|Was hat das Verstehen vermutlich erschwert?|Die laute Begleitmusik|Ein geänderter Text|Eine kürzere Sitzreihe|inference',
'Das Turnier|Erst wenn alle Teams angemeldet sind, werden die Gruppen ausgelost. Anschließend wird der Spielplan erstellt. Die Kapitäninnen erhalten ihn, bevor er am Eingang ausgehängt wird.|Was folgt direkt auf die Auslosung?|Der Spielplan wird erstellt.|Die Anmeldung beginnt.|Der Plan wird ausgehängt.|sequence',
]];
const hints = {
 detail:'Suche das Wort aus der Frage im Text. Lies den Satz noch einmal.',
 sequence:'Was geschieht zuerst? Was folgt danach?',
 inference:'Verbinde die Hinweise im Text miteinander.',
 purpose:'Überlege, warum jemand das macht.',
};
export const readingVariety = texts.flatMap((rows,g)=>rows.map((row,i)=>{
 const [title,passage,question,answer,b,c,objective]=row.split('|');
 const choices=[b,c];
 const answerIndex=([2,0,1,1,0,2][i]+g)%3;
 choices.splice(answerIndex,0,answer);
 return {id:'lesen-'+(g+1)+'-'+(13+i),grade:g+1,title,paragraphs:[passage],question,choices,answerIndex,
 hint:hints[objective],competency:'round.reading.'+objective};
}));
