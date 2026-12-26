import { writeFileSync } from 'node:fs';

const curriculum = [];
let choiceCount = 0;
const areas = [
  'Hören und Sprechen',
  'Lesen',
  'Verfassen von Texten',
  'Rechtschreiben und Sprachbetrachtung',
];

function unit(id, title, goals, ...tasks) {
  const skill = Number(id.slice(-2));
  const area = areas[skill <= 2 ? 0 : skill <= 4 ? 1 : skill <= 6 ? 2 : 3];
  curriculum.push({ id, area, title, goals: goals ? goals.split(' ') : [], tasks });
}

function activity(kind, prompt, context, hint, explanation, details) {
  return { kind, prompt, ...(context ? { context } : {}), hint, explanation, ...details };
}

function choice(prompt, context, hint, explanation, answer, ...options) {
  const answerIndex = choiceCount % (options.length + 1);
  choiceCount += 1;
  options.splice(answerIndex, 0, answer);
  return activity('choice', prompt, context, hint, explanation, { options, answer });
}

function order(prompt, context, hint, explanation, ...sequence) {
  return activity('order', prompt, context, hint, explanation, { sequence });
}

function work(prompt, context, hint, explanation, ...steps) {
  return activity('work', prompt, context, hint, explanation, { steps });
}

function writing(prompt, context, hint, explanation, ...steps) {
  return activity('writing', prompt, context, hint, explanation, { steps });
}

unit('D1.01', 'Ein Gespräch führen', 'A1.03',
  choice('Was kannst du sagen?', 'Ihr wollt beide denselben Ball.', 'Du kannst sagen, was du möchtest.',
    'Mit einer ruhigen Bitte könnt ihr eine Lösung finden.', 'Können wir uns abwechseln?', 'Gib ihn sofort her!', 'Du darfst nie mitspielen!'),
  work('Macht eine Gesprächsregel für eure Runde.', 'Zwei Kinder wollen zugleich vom Wochenende erzählen.', 'Eine Person erzählt, die andere hört zu.',
    'Eine Gesprächsregel kann helfen, damit alle zu Wort kommen.',
    'Besprecht, was beide Kinder brauchen.', 'Sagt gemeinsam eine Regel.', 'Probiert sie aus. Prüft, ob ihr beide erzählen konntet.'),
  work('Spielt ein Gespräch über euer Pausenspiel.', '', 'Beginne zum Beispiel mit „Was möchtest du spielen?“',
    'Fragen und Antworten helfen euch, euch zu einigen.',
    'Frage nach einer Spielidee.', 'Höre die Antwort an und sage deine eigene Idee.', 'Sagt, worauf ihr euch geeinigt habt.'));

unit('D1.02', 'Mit Gesicht, Händen und Stimme sprechen', 'A1.01 A1.02',
  choice('Wie kannst du leise um Hilfe bitten?', 'In der Bücherei lesen gerade alle.', 'Überlege, wie die anderen weiterlesen können.',
    'Leise zu sprechen passt hier zur Situation.', 'Kannst du mir bitte helfen? (flüstern)', 'Hilfe! (rufen)', 'Auf den Tisch klopfen.'),
  work('Spielt zwei Begrüßungen.', 'Du siehst ein Kind am Spielplatz. Du kommst dann in die Schulbibliothek.', 'Mit einem Lächeln kannst du auch ohne Worte grüßen.',
    'Worte, Gesicht und Hände können zusammen zeigen, wie du jemanden begrüßt.',
    'Grüße das Kind mit deiner Stimme und einer Bewegung.', 'Grüße in der Bibliothek zuerst ohne Stimme, dann leise.', 'Tauscht die Rollen. Sag, welche Begrüßung wo gut gepasst hat.'),
  work('Zeig beim Sprechen, was du meinst.', '„Hier kommt eine kleine Maus. Jetzt kommt ein großer Bär.“', 'Mach dich einmal klein und einmal groß.',
    'Stimme und Bewegung können die Größe zeigen.',
    'Sprich beide Sätze und bewege dich passend.', 'Zeig die beiden Tiere nur mit Bewegungen.', 'Lass raten und prüfe, ob deine Bewegungen zu den Tieren passen.'));

unit('D1.03', 'Laute verbinden und Wörter lesen', 'A1.04',
  choice('Welches Wort hörst du, wenn du die Laute verbindest?', 'M – au – s', 'Zieh M und au langsam zusammen.',
    'M, au und s ergeben zusammen Maus.', 'Maus', 'Haus', 'Mus'),
  choice('Was sollst du tun?', 'Lies den Zettel.\nMal ein Rad.', 'Lies erst „Mal“. Was sollst du malen?',
    'Auf dem Zettel steht, dass du ein Rad malen sollst.', 'Ein Rad malen.', 'Einen Hut malen.', 'Ein Rad holen.'),
  work('Lies die Wortgruppen und führe den Auftrag aus.', 'Hol Papier. Mal ein Haus.', 'Lies zuerst „Hol Papier“ und dann „Mal ein Haus“.',
    'Der erste Satz sagt, was du brauchst. Der zweite sagt, was du damit tust.',
    'Verbinde die Laute in „Haus“.', 'Lies jede Wortgruppe zusammenhängend laut vor.', 'Führe beide Sätze aus und vergleiche dein Bild mit dem Auftrag.'));

unit('D1.04', 'Einer Geschichte folgen', 'A1.05',
  order('Bringe die Geschichte in die richtige Reihenfolge.', 'Mira findet einen glatten Stein. Sie malt einen Stern darauf. Am Abend schenkt sie den Stein ihrem Opa.', 'Was findet Mira zuerst?',
    'Mira findet den Stein, bemalt ihn und schenkt ihn her.',
    'Mira findet den Stein.', 'Mira malt einen Stern.', 'Mira schenkt Opa den Stein.'),
  work('Spiele die Geschichte mit Händen und Geräuschen nach.', 'In einem Büchlein steht: „Tropf, tropf! Lea geht durch den Regen. Unter einem Baum sieht sie eine Schnecke. Sie wartet, bis die Schnecke im Gras ist.“', 'Klopfe mit zwei Fingern wie Regen.',
    'Geräusche und Bewegungen können dir helfen, die Geschichte wiederzuerzählen.',
    'Hör dir die Geschichte an oder lies sie.', 'Mach Regengeräusche und lass deine Finger wie die Schnecke kriechen.', 'Erzähle danach, was Lea tat. Vergleiche mit der Geschichte.'),
  work('Wähle mit jemandem eine kurze Geschichte aus.', 'Du kannst ein Kinderbuch oder eine digitale Vorlesegeschichte öffnen.', 'Schau das Titelbild an und frage, worum es geht.',
    'Titel, Bild und eine kurze Hör- oder Leseprobe helfen dir bei der Wahl.',
    'Schau zwei Angebote an und wähle eines aus.', 'Hör zu oder lies einige Sätze.', 'Erzähle, wer dabei war und was zuerst passiert ist.'));

unit('D1.05', 'Ein Erlebnis schreiben oder zeichnen', 'A1.07',
  choice('Welcher Satz passt zum Bild?', 'Auf dem Bild gießt Ada eine Blume.', 'Wer macht etwas? Was macht sie?',
    'Der Satz erzählt, was Ada auf dem Bild tut.', 'Ada gießt eine Blume.', 'Ada pflückt eine Blume.', 'Die Blume gießt Ada.'),
  writing('Erzähle und zeichne oder schreibe von deiner Pause.', '', 'Du kannst beginnen mit „Ich spiele …“ oder „Ich sehe …“.',
    'Dein Bild oder Satz hält einen Moment aus deiner Pause fest.',
    'Erzähle laut, was du erlebt hast.', 'Zeichne den Moment oder schreibe einen passenden Satz.', 'Zeige dein Bild oder lies deinen Satz vor. Erkennen andere deinen Moment?'),
  writing('Schreibe einen Satz zu einem Bild, das du selbst zeichnest.', 'Zeichne ein Tier, das etwas tut.', 'Beginne mit „Die Katze …“ oder „Der Hund …“, wenn dein Tier passt.',
    'Ein Satz kann sagen, wer etwas macht und was geschieht.',
    'Zeichne dein Tier und seine Bewegung.', 'Sprich einen passenden Satz und schreibe ihn auf.', 'Lies ihn vor und prüfe, ob er zum Bild passt.'));

unit('D1.06', 'Eine Erzählung klar machen', '',
  choice('Welche Frage hilft beim Zuhören?', 'Ivo erzählt: „Dann ist sie in den Garten gelaufen.“ Du weißt noch nicht, wer „sie“ ist.', 'Frage nach der Person oder dem Tier.',
    'Mit der Frage kannst du herausfinden, wer gelaufen ist.', 'Wer ist in den Garten gelaufen?', 'War es gestern?', 'Ist der Garten groß?'),
  work('Erzähle den Weg eines verschwundenen Balls.', 'Zuerst rollt der Ball los. Am Ende ist er unter einer Bank.', 'Überlege, woran der Ball vorbeigerollt sein könnte.',
    'Eine Antwort auf eine Frage kann deine Erzählung klarer machen.',
    'Erzähle Anfang, Mitte und Ende.', 'Bitte jemanden, eine Frage zu einer unklaren Stelle zu stellen.', 'Erzähle die Stelle noch einmal mit der fehlenden Antwort.'),
  writing('Ergänze einen fehlenden Teil.', '„Ich nahm etwas aus der Schultasche und zeichnete damit.“', 'Womit kannst du zeichnen?',
    'Ein genaues Wort sagt, was aus der Schultasche kam.',
    'Lies den Satz laut.', 'Schreibe ihn mit einem genauen Wort für „etwas“.', 'Lies vor und frage, ob man nun weiß, womit du gezeichnet hast.'));

unit('D1.07', 'Laute, Silben und Schriftzeichen', 'A1.08',
  choice('Welchen Laut hörst du am Anfang von „Lampe“?', '', 'Sprich „Lampe“ langsam und halte am Anfang kurz an.',
    'Das Wort „Lampe“ beginnt mit L.', 'L', 'M', 'P'),
  work('Spiele mit Lauten und Silben.', 'Lama, Limo, Lama', 'Bei „La-ma“ kannst du zweimal klatschen.',
    'Silben kannst du klatschen. Die einzelnen Laute hörst du beim langsamen Sprechen.',
    'Klatsche die Silben von „Lama“ und „Limo“.', 'Sag „Limo“ langsam in seinen einzelnen Lauten.', 'Schreib L und M auf und zeige auf den Anfangsbuchstaben beider Wörter.'),
  writing('Schreibe den kurzen Satz ab und dann aus dem Kopf.', 'Lili malt.', 'Schau auf das große L und den Punkt.',
    'Der Satz beginnt mit einem großen L und endet mit einem Punkt.',
    'Fahre L und l mit dem Finger in der Luft nach.', 'Schreibe den Satz ab. Decke ihn zu und schreibe ihn noch einmal.', 'Vergleiche Buchstaben, Wortabstände und Punkt mit der Vorlage.'));

unit('D1.08', 'Genau hören und richtig schreiben', '',
  choice('Welches Wort passt zu den Lauten?', 'Du willst „Nase“ schreiben.', 'Sprich Na-se langsam. Was hörst du am Anfang?',
    '„Nase“ beginnt mit N und hat die Silben Na und se.', 'Nase', 'Mase', 'Base'),
  writing('Übe drei Wörter mit Augen, Ohren und Hand.', 'Rose, Tafel, Dose', 'Sprich das Wort in Silben und merke dir alle Buchstaben.',
    'Beim Prüfen merkst du, welcher Buchstabe dir schon sicher gelingt.',
    'Lies und sprich jedes Wort in Silben.', 'Sieh die Wörter genau an und schreibe sie ab.', 'Decke sie zu, schreibe sie erneut und vergleiche.'),
  work('Suche den Unterschied beim Sprechen und Lesen.', 'Dose – Rose', 'Nur der erste Laut ist anders.',
    'Ein anderer Anfangslaut kann die Bedeutung des ganzen Wortes ändern.',
    'Sprich beide Wörter und höre auf den Beginn.', 'Zeige auf die Buchstaben, die verschieden sind.', 'Schreibe abwechselnd beide Wörter und prüfe die Anfänge.'));

unit('D1.09', 'Verwandte Wörter entdecken', '',
  choice('Wie heißt es, wenn du mehrere Bälle siehst?', 'ein Ball – viele …', 'Sprich „Ball“ und dann seine Mehrzahl.',
    'Die Mehrzahl von „Ball“ ist „Bälle“. Aus a wird ä.', 'Bälle', 'Ballen', 'Ball'),
  work('Zeige eins und viele.', 'Hund – Hunde; Bild – Bilder', 'Male zu beiden Wörtern ein Bild und daneben mehrere.',
    'Beim Sprechen und Schreiben kannst du erkennen, wie sich die Wortform ändert.',
    'Sag „ein Hund“ und „viele Hunde“. Wiederhole es mit „Bild“.', 'Schreib die vier Formen zu den Bildern.', 'Kreise die Teile ein, die bei der Mehrzahl dazukommen.'),
  writing('Mache Dinge mit Wörtern klein.', 'Haus, Maus', 'Für eine kleine Maus kannst du „Mäuschen“ sagen.',
    'In „Häuschen“ und „Mäuschen“ wird aus au ein äu. Beide enden mit „chen“.',
    'Sag die kleinen Formen laut.', 'Schreib zu einem der kleinen Tiere oder Dinge einen Satz.', 'Prüfe, ob dein kleines Wort mit „chen“ endet.'));

unit('D1.10', 'Sprechen, Schreiben und Sätze erkennen', 'A1.06',
  choice('Was ist ein ganzer Satz?', '', 'Ein ganzer Satz kann sagen, wer etwas tut.',
    '„Mia holt den Ball.“ sagt, wer etwas tut und was sie holt.', 'Mia holt den Ball.', 'Der rote Ball', 'Mia und Ali'),
  work('Hört und schreibt ein Wort aus einer anderen Sprache.', 'Das Wort „Team“ kommt aus dem Englischen. Es wird ungefähr „Tiem“ gesprochen.', 'Ein Team ist eine Gruppe, die zusammenarbeitet.',
    'Manche Wörter werden anders geschrieben, als du es nach dem Hören erwartest.',
    'Sprich „Team“ und schau auf ea.', 'Schreibe einen Satz mit „Team“.', 'Lest eure Sätze vor und besprecht gemeinsam, was ihr bei „Team“ hört und seht.'),
  work('Finde die Satzgrenze in einem gesprochenen Text.', 'Lies mit einer Pause nach „heute“: „Ali malt heute. Mia spielt draußen.“', 'Ein Punkt trennt hier zwei Gedanken.',
    'Die Sprechpause kann dir helfen, beim Schreiben einen Satz zu beenden.',
    'Lies beide Sätze laut mit Pause.', 'Schreib beide Sätze auf und kreise die Punkte ein.', 'Zeig jemandem, wo deine Pause im geschriebenen Text zu finden ist.'));

unit('D2.01', 'Fair miteinander reden', 'A2.03',
  choice('Welcher Satz hilft in diesem Gespräch?', 'Im Spiel nimmt Toni den Würfel, bevor du fertig bist.', 'Sag, was passiert ist und was du brauchst.',
    'Du beschreibst die Situation und bittest um eine konkrete Lösung.', 'Ich bin noch dran. Gibst du mir den Würfel bitte zurück?', 'Du bist immer gemein!', 'Jetzt bist du nie mehr dran.'),
  work('Findet eine Regel für ein gemeinsames Spiel.', 'Manche rufen die Lösung, bevor jemand nachdenken konnte.', 'Überlegt, wie alle mitspielen können.',
    'Eine gemeinsam besprochene Regel gibt allen eine Gelegenheit zum Antworten.',
    'Lass jede Person ausreden.', 'Wiederhole einen Vorschlag und begründe deinen eigenen.', 'Legt eine Regel fest und prüft sie in einer Proberunde.'),
  work('Einigt euch auf ein Pausenspiel.', 'Eine Person will laufen, die andere möchte im Schatten bleiben.', 'Frage nach dem Grund für den Wunsch.',
    'Wer nachfragt und gut zuhört, kann einen Vorschlag für beide machen.',
    'Nennt abwechselnd eure Gründe.', 'Sucht zwei Lösungen und wählt gemeinsam eine aus.', 'Erklärt beide, warum eure Wahl passt.'));

unit('D2.02', 'Deutlich und lebendig sprechen', 'A2.01 A2.02',
  choice('Wie sprichst du den Satz, damit alle beim Vorlesen merken, dass du Hilfe brauchst?', '„Warte auf mich!“', 'Achte auch auf die Wortenden.',
    'Deutliche Wörter und eine passende Betonung machen den Ruf verständlich.',
    'Deutlich und mit betontem „warte“.', 'So schnell wie möglich.', 'Ganz leise und undeutlich.'),
  work('Spielt eine Fundsachen-Szene.', 'Ein Kind hat in der Turnhalle eine Kappe gefunden, das andere sucht sie.', '„Ich suche meine blaue Kappe.“ ist ein möglicher Anfang.',
    'Standardsprache, gut hörbare Wortenden und passende Gesten helfen beim Verstehen.',
    'Beschreibt die Kappe mit ganzen Sätzen.', 'Wechselt die Rollen und verändert Mimik und Gestik passend.', 'Sagt einander, welches Wort besonders deutlich zu hören war.'),
  work('Sprich dieselben Wörter mit zwei Gefühlen.', '„Da bist du ja!“', 'Du kannst einmal erleichtert und einmal überrascht klingen.',
    'Die Stimme kann zeigen, wie ein Satz gemeint ist.',
    'Sprich den Satz zweimal mit anderer Betonung.', 'Zeige das Gefühl auch mit deinem Gesicht.', 'Lass jemanden beide Gefühle erraten und hör dir die Begründung an.'));

unit('D2.03', 'Flüssig lesen und Wichtiges finden', 'A2.04',
  choice('Was muss vor dem Gießen passieren?', 'Bohnen säen\nFülle den Becher mit Erde. Drücke die Bohne in die Erde. Gieße ein wenig Wasser dazu.', 'Suche den Satz vor „Gieße“.',
    'Die Bohne kommt vor dem Gießen in die Erde.', 'Die Bohne in die Erde drücken.', 'Den Becher ausleeren.', 'Die Bohne aus der Erde holen.'),
  work('Lies die Anleitung zweimal laut.', 'Falte ein Blatt in der Mitte. Öffne es wieder. Zeichne auf jede Hälfte einen Kreis.', 'Mache an jedem Punkt eine kleine Pause.',
    'Die Sätze geben je einen Arbeitsschritt an. Mit Pausen versteht man sie leichter.',
    'Lies zunächst langsam und finde zu jedem Satz das Tunwort.', 'Lies erneut mit Pausen zwischen den Schritten.', 'Führe die Anleitung aus und prüfe dein Blatt.'),
  choice('Welches Wort verrät dir sofort, worum es geht?', 'Gib der Pflanze Licht und Wasser. Stell sie ans Fenster.', 'Suche etwas, um das du dich kümmern kannst.',
    '„Pflanze“ nennt den Gegenstand, um den sich alle Hinweise drehen.', 'Pflanze', 'gib', 'ans'));

unit('D2.04', 'Zwischen den Zeilen lesen', 'A2.05',
  choice('Was ist wahrscheinlich passiert?', 'Noa stellt die nassen Stiefel zur Tür. Aus dem Schirm tropft Wasser. „Jetzt ist mir wieder warm“, sagt Noa.', 'Weshalb braucht jemand einen Schirm?',
    'Nasse Stiefel und der tropfende Schirm sind Hinweise auf Regen.', 'Noa war draußen im Regen.', 'Noa hat im Bett gelesen.', 'Noa war in trockener Turnkleidung.'),
  work('Lies die Szene und spiele sie nach.', 'Im Bilderbuch steht: „Auf einmal hörte Daria ein Rascheln. Sie hielt den Atem an. Dann sprang der kleine Kater aus dem Laub.“', 'Knülle Papier für das Rascheln und achte darauf, wie lange du die Spannung hältst.',
    'Geräusche und Pausen können Spannung zeigen. Der Fund löst sie auf.',
    'Lies die Szene aus dem Buch oder vom Bildschirm.', 'Spiele sie mit einem Raschelgeräusch nach.', 'Sage jemandem, wie du die Szene findest, und nenne eine passende Textstelle.'),
  work('Wähle zwei Angebote für zwei verschiedene Zwecke.', 'Du möchtest wissen, was ein Igel frisst. Abends möchtest du eine Geschichte vorgelesen bekommen.', 'Suche ein Sachbuch oder einen Sachtext und eine Geschichte.',
    'Ein Sachtext beantwortet Fragen. Eine Geschichte kannst du zum Vergnügen lesen oder hören.',
    'Wähle einen Text, in dem du etwas über Igel findest.', 'Wähle eine Geschichte aus einem Buch oder einer digitalen Sammlung.', 'Nenne etwas, das du aus dem Sachtext gelernt hast, und etwas, das dir an der Geschichte gefällt.'));

unit('D2.05', 'Eine Nachricht und eine eigene Geschichte schreiben', 'A2.06 A2.07',
  choice('Welche Nachricht lädt zum Lesen ein?', 'Das Lesetreffen ist am Dienstag in der Bibliothek.', 'Gib in der Nachricht an, wann und wo ihr euch trefft.',
    'Diese Einladung nennt den Anlass, den Tag und den Ort.',
    'Komm am Dienstag zum Lesetreffen in die Bibliothek!', 'Am Dienstag regnet es vielleicht.', 'Meine Bücher stehen im Regal.'),
  writing('Schreibe eine Einladung zu einem Spiel deiner Wahl.', '', 'Sag sie zuerst laut. „Komm am …“ kann dir beim Schreiben helfen.',
    'Eine Einladung nennt, wer willkommen ist, was geplant ist, wann und wo es stattfindet.',
    'Erzähle, welches Spiel du aussuchst.', 'Schreibe deine Einladung mit Anrede und Gruß.', 'Prüfe, ob Spiel, Tag, Zeit und Ort klar sind.'),
  writing('Schreibe eine kurze Geschichte zu deinem liebsten Spielzeug.', 'Stell dir vor, es erwacht für einen Tag zum Leben.', 'Wähle ein Geräusch, eine Überraschung oder eine lustige Bewegung.',
    'Ein Anfang, eine Überraschung und ein Ende helfen beim Lesen.',
    'Erzähle einem Menschen oder dir selbst deine Idee.', 'Schreibe drei bis fünf Sätze.', 'Lies vor und prüfe, ob die Überraschung verständlich ist.'));

unit('D2.06', 'Kurze Texte verbessern', '',
  choice('Was fehlt der Nachricht?', '„Komm um drei Uhr zu meiner Feier!“', 'Eine eingeladene Person muss den Weg finden.',
    'In der Nachricht fehlt der Ort der Feier.', 'Wo die Feier ist.', 'Wie alt der Stift ist.', 'Welche Schuhe du trägst.'),
  writing('Verbessere die Nachricht.', '„am Freitag fahren wir schwimmen Bring etwas mit.“', 'Prüfe den Satzanfang, den Punkt und den genauen Gegenstand.',
    'Ein genauer Gegenstand und klare Satzgrenzen machen die Nachricht leichter lesbar.',
    'Markiere den fehlenden Punkt und den kleinen Satzanfang.', 'Sag, was jemand zum Schwimmen mitbringen soll. Schreibe die ganze Nachricht neu.', 'Lies sie vor und prüfe, ob der Auftrag klar ist.'),
  writing('Lies deinen eigenen kurzen Text laut und verbessere eine Stelle.', 'Nimm zum Beispiel deine letzte Einladung oder schreibe zwei Sätze über die Pause.', 'Stockst du beim Vorlesen, schau dir die Stelle genauer an.',
    'Lautes Lesen und eine kleine Prüfliste helfen beim Überarbeiten.',
    'Prüfe, ob jemand beim Lesen weiß, wer was tut.', 'Prüfe große Satzanfänge und Satzzeichen.', 'Verbessere eine Stelle und lies sie noch einmal.'));

unit('D2.07', 'Schulschrift und Übungswörter', 'A2.09',
  choice('Welches Wort steht richtig im Satz?', 'Die … hängt an der Wand. Man kann die Zeit darauf sehen.', 'Sprich das Wort und sieh auf die Schreibweise.',
    '„Uhr“ hat ein h nach dem U und wird hier als Nomen großgeschrieben.', 'Uhr', 'Ur', 'uhr'),
  writing('Schreibe „die Uhr“ und „die Schule“ in deiner Schulschrift.', 'Nimm dein Schreibheft oder eine Schulschrift-Vorlage aus der Klasse.', 'Vergleiche bei jedem Wort die Form und Höhe der Buchstaben mit der Vorlage.',
    'Die Vorlage hilft bei Buchstabenform und Verbindungen. Beim Wort „Uhr“ bleibt das h stehen.',
    'Fahre U, h und S in der Vorlage nach.', 'Schreibe beide Wortgruppen und „Die Uhr ist in der Schule.“ ins Heft.', 'Prüfe Form, Abstände und Schreibweise, dann vergleiche mit der Vorlage.'),
  work('Spiele mit Reimen und schreibe sie auf.', 'Haus, Maus, Hase, Nase', 'Höre jeweils ab dem betonten Selbstlaut bis zum Ende.',
    'Haus und Maus reimen sich. Hase und Nase reimen sich ebenfalls.',
    'Sag alle Wörter laut.', 'Lege oder schreibe die Reimpaare nebeneinander.', 'Erfinde einen Reim mit einem der Paare und lies ihn laut.'));

unit('D2.08', 'Wörter zerlegen und alphabetisch suchen', 'A2.08',
  order('Ordne die Wörter nach dem Alphabet.', 'Ball, Boot, Blume', 'Alle beginnen mit B. Sieh auf den zweiten Buchstaben.',
    'Nach B folgen hier a, l und o in dieser Reihenfolge.', 'Ball', 'Blume', 'Boot'),
  choice('Aus welchen Wörtern besteht „Schultasche“?', '', 'Suche ein Wort für einen Ort und ein Wort für etwas zum Tragen.',
    'Schultasche setzt sich aus Schule und Tasche zusammen. Bei „Schule“ fällt das e weg.',
    'Schule und Tasche', 'Schuh und Tasche', 'Schule und Tasse'),
  writing('Baue und prüfe Wörter mit „Tür“.', 'Garten, Haus, Keller', 'Zusammengesetzte Nomen beginnen groß.',
    'Gartentür, Haustür und Kellertür sind zusammengesetzte Nomen.',
    'Bilde drei Wörter und markiere jeweils die Stelle zwischen den Teilen.', 'Schreibe sie zuerst aus dem Kopf und dann nach dem Alphabet geordnet.', 'Suche eines im Wörterbuch. Prüfe den großen Anfangsbuchstaben und erkläre die Regel.'));

unit('D2.09', 'Wörter verändern und Wortfamilien bilden', '',
  choice('Welches Wort gehört zu „spielen“?', 'Wortfamilie „spiel“', 'Suche den Wortteil spiel.',
    '„Spielplatz“ hat den gemeinsamen Wortstamm spiel.', 'Spielplatz', 'Sprungbrett', 'Platsch'),
  choice('Was ändert die Vorsilbe?', 'aufmachen – zumachen', 'Denk an eine Tür.',
    '„Zumachen“ bedeutet hier schließen. „Aufmachen“ bedeutet öffnen.',
    'Die Tür wird geschlossen.', 'Die Tür geht höher hinauf.', 'Die Tür wird blau.'),
  writing('Sammle Wörter zum Stamm „mal“.', 'malen, bemalen, Malstift', 'Du kannst „ausmalen“ ergänzen.',
    'Der gemeinsame Stamm verbindet Wörter einer Familie. Andere Wortteile verändern ihre Bedeutung.',
    'Schreibe die drei Wörter ab und unterstreiche mal oder Mal.', 'Ergänze ein weiteres Wort und sprich über seine Bedeutung.', 'Schreibe Sätze mit „bemalen“ und „ausmalen“ und prüfe, ob beide verschiedenes Tun zeigen.'));

unit('D2.10', 'Sätze bauen und Satzzeichen sprechen', 'A2.10',
  order('Baue den Satz. Beginne mit „Lina“.', 'Ein Aussagesatz.', 'Das Tunwort kommt in diesem Satz nach Lina.',
    '„Lina liest ein Buch.“ sagt, wer etwas tut und was sie liest.', 'Lina', 'liest', 'ein Buch.'),
  choice('Welches Zeichen passt zur Frage?', 'Kommt Jona heute…', 'Du willst eine Antwort wissen.',
    'Das Fragezeichen steht am Ende einer Frage.', '?', '.', '!'),
  work('Lest, verändert und besprecht einen Satz.', 'Der flinke Hund läuft.', '„Hund“ nennt ein Tier. „läuft“ sagt, was es tut. „flink“ beschreibt, wie der Hund ist.',
    'Beim Verändern merkst du, was ein Namenwort, ein Tunwort und ein Eigenschaftswort im Satz beitragen.',
    'Schreibt den Satz ab und markiert die drei Wortarten.', 'Ersetzt „flinke“ oder „Hund“ und schreibt den neuen Satz.', 'Macht daraus eine Frage. Lest beide Sätze vor und besprecht Satzzeichen und Betonung.'));

unit('D3.01', 'Zuhören, nachfragen und zusammenfassen', 'A3.01 A3.02',
  choice('Welche Nachfrage hilft, den Vorschlag umzusetzen?', '„Wir könnten am Donnerstag im Schulhof Müll sammeln.“', 'Prüfe, welche wichtige Einzelheit du noch nicht gehört hast.',
    'Mit der Frage nach der Uhrzeit kann die Gruppe das Vorhaben planen.',
    'Um wie viel Uhr treffen wir uns?', 'Findest du Mathe spannend?', 'Ist heute Dienstag?'),
  work('Hört eine Meldung und plant, wie ihr einem Tier Raum gebt.', 'Lasst euch vorlesen: „Am Rand des Schulhofs sitzt ein Igel. Er hat sich unter einem Laubhaufen versteckt. Die Hausmeisterin bittet euch, dort Abstand zu halten.“', 'Merke dir Tier, Ort und Bitte.',
    'Eine Zusammenfassung hält den Ort und die Bitte fest. Der Abstand lässt dem Igel seine Ruhe.',
    'Hör erst zu und fasse die drei wichtigen Angaben zusammen.', 'Besprecht, was der Igel und die spielenden Kinder brauchen.', 'Gebt den Tipp mit ruhiger Stimme und einer passenden Handbewegung weiter.'),
  writing('Spielt einen Klassenrat und haltet euren Beschluss fest.', 'Ein Kind möchte in der Pause lesen. Andere möchten am selben Ort mit einem Ball spielen.', 'Wechselt vor einer Entscheidung die Rollen.',
    'Ein guter Beschluss berücksichtigt beide Sichtweisen und sagt, wer was tun soll.',
    'Spielt je eine Rolle, hört genau zu und fragt bei Unklarheiten nach.', 'Tauscht die Rollen. Sucht anschließend eine Lösung, die für beide passt.', 'Schreibt den Beschluss in zwei Sätzen auf und prüft, ob beide Anliegen vorkommen.'));

unit('D3.02', 'Einen Beitrag passend vortragen', 'A3.03',
  choice('Welcher Einstieg passt zu einer Präsentation vor der Klasse?', 'Du willst zeigen, wie ein selbst gebauter Kompass funktioniert.', 'Sage gleich, was die Klasse erfahren wird.',
    'Mit einer Begrüßung und einer klaren Ankündigung wissen die Zuhörenden, worum es geht.',
    'Guten Morgen! Ich zeige euch heute, wie mein Kompass funktioniert.', 'Was willst du?', 'Also, da ist halt so ein Ding.'),
  work('Stelle einen Lieblingsgegenstand vor.', '', 'Nenne den Namen, zwei Merkmale und einen Grund, warum du ihn gewählt hast.',
    'Ein klarer Aufbau und passende Gesten helfen dem Publikum beim Zuhören.',
    'Trage deinen Beitrag in Standardsprache vor und zeige dabei auf ein Merkmal.', 'Lass dir eine Frage stellen und antworte in einem ganzen Satz.', 'Bitte um Rückmeldung zu Aussprache und Gestik und übe den Einstieg erneut.'),
  work('Spielt zwei kurze Gespräche über ein verlorenes Heft.', 'Frag zuerst ein befreundetes Kind, dann eine erwachsene Person im Sekretariat.', 'Überlege, wie du grüßt, wen du mit „du“ oder „Sie“ ansprichst und was du fragst.',
    'Die Wortwahl und die Anrede können sich ändern, obwohl es in beiden Gesprächen um dasselbe Heft geht.',
    'Spielt zuerst das Gespräch mit dem Kind.', 'Spielt dann das Gespräch im Sekretariat und nutzt ganze Sätze.', 'Vergleicht Anrede, Wortwahl und Gestik bei beiden Gesprächen.'));

unit('D3.03', 'Nach einem Leseziel suchen', 'A3.04',
  choice('Wo findest du am schnellsten, wann Bücher zurückgegeben werden müssen?', 'Aushang der Bibliothek\nÖffnungszeiten: Montag und Donnerstag\nAusleihe: höchstens zwei Bücher\nRückgabe: spätestens nach drei Wochen', 'Überfliege die Wörter vor den Doppelpunkten.',
    'Der Abschnitt „Rückgabe“ nennt die Frist.', 'Unter „Rückgabe“.', 'Unter „Ausleihe“.', 'Unter „Öffnungszeiten“.'),
  work('Finde zwei Angaben in einem Aushang.', 'Fahrradwerkstatt\nWann: Freitag, 15 Uhr\nOrt: Werkraum\nMitbringen: Fahrrad und eine Luftpumpe, falls vorhanden', 'Suche nur in den Zeilen, die deine Fragen beantworten.',
    'Die Angaben „Wann“ und „Mitbringen“ beantworten deine Fragen, ohne dass du jede Zeile genau lesen musst.',
    'Frag dich, wann die Werkstatt beginnt und was du mitnehmen sollst.', 'Überfliege den Aushang und zeige auf passende Stichwörter.', 'Lies die Fundstellen genau und erkläre, was „falls vorhanden“ hier bedeutet.'),
  choice('Welche Strategie hilft bei dem unbekannten Wort?', '„Der Igel ist nachtaktiv. Tagsüber schläft er meist.“ Du kennst „nachtaktiv“ noch nicht.', 'Sieh auf die Wortteile und den zweiten Satz.',
    '„Nacht“ und der Hinweis auf das Schlafen am Tag helfen beim Erschließen.',
    'Wortteile und Nachbarsatz nutzen.', 'Den ganzen Text auswendig lernen.', 'Nur die Satzzeichen zählen.'));

unit('D3.04', 'Über eine Geschichte nachdenken', 'A3.05',
  choice('Welche Deutung passt zur Szene?', 'Lena wollte allein gewinnen. Als sie sah, dass Amirs Brücke wackelte, legte sie ihren letzten Holzklotz darunter. „Testen wir beide zusammen“, sagte sie.', 'Achte darauf, was Lena am Anfang will und was sie am Ende tut.',
    'Lena hilft Amir mit ihrem letzten Klotz und schlägt eine gemeinsame Probe vor.',
    'Am Ende ist Lena Zusammenarbeit wichtig.', 'Amir nimmt Lena den Klotz weg.', 'Lena möchte die Brücke kaputt machen.'),
  work('Spielt die Brückenszene und besprecht ihre Wirkung.', 'Lena hilft Amir, obwohl sie gern gewinnen wollte.', 'Klacke mit zwei Holzstücken für das Wackeln. Wähle eine Haltung, die zu deiner Figur passt.',
    'Die Sichtweisen der Figuren und deine Erfahrungen können zu verschiedenen begründeten Deutungen führen.',
    'Lest die Szene auf dem Bildschirm und spielt sie mit Bauklötzen nach.', 'Wechselt die Rollen und verändert den Schluss einmal.', 'Vergleicht beide Schlüsse. Erzähle von einer ähnlichen Situation und begründe, welcher Schluss dir besser gefällt.'),
  work('Vergleiche eine Figur aus einem Buch mit einer Figur vom Bildschirm.', 'Wähle zwei kurze Geschichten, die du kennst.', 'Suche in jeder Geschichte eine schwierige Entscheidung.',
    'An einzelnen Entscheidungen kannst du Gemeinsamkeiten und Unterschiede zeigen.',
    'Lies eine Stelle aus jeder Geschichte nach.', 'Erkläre, was beide Figuren wollen und wie sie handeln.', 'Sage, mit welcher Figur du dich leichter identifizieren kannst. Nenne eine Textstelle.'));

unit('D3.05', 'Eine Erzählung und eine Anleitung planen', 'A3.06',
  order('Ordne die Arbeitsschritte einer Faltanleitung.', 'Ein Blatt für eine Grußkarte', 'Zum Endergebnis kommt man über Festlegen der Falte und Glattstreichen.',
    'Du legst das Blatt zuerst hin, führst die Kanten zusammen und drückst danach die Falte fest.',
    'Lege ein Blatt quer vor dich.', 'Führe die beiden kurzen Kanten zusammen.', 'Streiche die entstandene Falte glatt.'),
  writing('Plane und schreibe eine Erzählung zu einem Hobby deiner Wahl.', 'Mitten im Hobby geht plötzlich etwas schief.', 'Notiere für Anfang, Problem und Lösung jeweils ein Stichwort.',
    'Die drei Teile machen sichtbar, was sich in deiner Erzählung verändert.',
    'Erzähle deine Idee in eigenen Worten.', 'Ordne deine Stichwörter und schreibe deine Geschichte.', 'Unterstreiche Anfang, Problem und Lösung mit verschiedenen Farben.'),
  writing('Schreibe eine Anleitung zu einem Spiel, das du gut kennst.', 'Eine Person soll das Spiel mit deinem Text lernen können.', 'Sage zuerst mündlich, was man braucht und wie man beginnt.',
    'Eine brauchbare Anleitung nennt Material, Schritte und das Spielende.',
    'Sammle Material und Regeln in Stichwörtern.', 'Schreibe die Schritte in der richtigen Reihenfolge.', 'Lass jemanden nach deiner Anleitung anfangen. Ergänze einen fehlenden Hinweis.'));

unit('D3.06', 'Leserfreundlich überarbeiten', 'A3.07',
  choice('Welche Stelle ist gut gelungen, weil sie eine Bewegung genau beschreibt?', 'Drei Sätze über eine Katze', 'Bei welchem Satz kannst du dir den Weg der Katze vorstellen?',
    '„Huschte unter die Bank“ zeigt die Art und Richtung der Bewegung.',
    'Die Katze huschte unter die Bank.', 'Die Katze war da.', 'Ich sah eine Katze.'),
  writing('Überarbeite eine Ankündigung für jüngere Kinder.', '„Die Veranstaltung beginnt pünktlich. Die Teilnehmenden benötigen Schreibmaterial.“\nEs geht um eine Malstunde im Werkraum am Mittwoch um 14 Uhr.', 'Wähle einfache Wörter und ergänze die Angaben, die ein Gast braucht.',
    'Ein klarer Name, Tag, Zeit und Ort helfen den Kindern, den Termin zu finden.',
    'Markiere schwierige Wörter sowie fehlende Zeit- und Ortsangaben.', 'Schreibe eine passende Einladung und prüfe schwierige Wörter mit Wörterbuch oder Suchfunktion.', 'Lies sie wie ein eingeladener Gast und prüfe, ob du weißt, wann und wohin du kommen sollst.'),
  work('Überarbeitet eine Stelle in einem eigenen Text.', 'Wählt eine Geschichte aus eurem Heft oder am Bildschirm.', 'Sucht zuerst eine Stelle, an der ihr eine Bewegung oder Stimmung gut erkennt.',
    'Ein Kriterium für eine gelungene Stelle kannst du auf eine schwächere Stelle übertragen.',
    'Markiert eine gelungene Stelle und benennt das Merkmal.', 'Wählt eine unklare Stelle und überarbeitet sie anhand desselben Merkmals.', 'Vergleicht beide Fassungen und entscheidet, welche verständlicher wirkt.'));

unit('D3.07', 'Rechtschreibregeln beim Schreiben anwenden', 'A3.08',
  choice('Welche Form begründet das d in „Hund“?', '', 'Verlängere das Wort, damit nach dem letzten Laut ein Selbstlaut folgt.',
    'Bei „Hunde“ hörst du das d deutlich.', 'Hunde', 'Hut', 'Huhn'),
  writing('Zerlege, verlängere und übe deine Wörter.', 'Hund, Hand, Korb, Spielplatz', 'Schreibe zuerst Hund – Hunde. Bei Spielplatz hilft das Zerlegen.',
    'Verlängern macht den letzten Mitlaut hörbar. Zusammensetzungen kannst du in bekannte Wörter zerlegen.',
    'Verlängere Hund, Hand und Korb und unterstreiche die hörbaren Mitlaute.', 'Zerlege Spielplatz und bilde ein weiteres Wort mit „Spiel“.', 'Schreibe alle Wörter einmal aus dem Kopf und prüfe sie mit den verlängerten oder zerlegten Formen.'),
  writing('Schreibe zwei Wörter mit kurzem betontem Selbstlaut sicher.', 'Sonne, Tasse', 'Hinter o und a steht hier je ein doppelter Mitlaut.',
    '„Sonne“ hat nn und „Tasse“ hat ss. Vergleiche die Stellen nach den kurzen Selbstlauten.',
    'Lies die Wörter laut und markiere o und a.', 'Schreibe zu jedem Wort einen Satz und decke die Vorlage zu.', 'Schreibe die Wörter noch einmal alleine. Prüfe, wo ein Mitlaut doppelt ist.'));

unit('D3.08', 'Strategien und Nachschlagehilfen nutzen', '',
  choice('Welche Schreibweise kannst du mit „Baum“ erklären?', 'Viele … stehen im Park.', 'Die Mehrzahl gehört zum Wort Baum.',
    'Beim Ableiten von „Baum“ erkennst du, warum „Bäume“ mit äu geschrieben wird.',
    'Bäume', 'Beume', 'Bäuhme'),
  choice('Bei welchem Wort hilft Nachschlagen für die Schreibweise des langen i?', 'i oder ie?', 'Ein Merkwort kann eine seltener vorkommende Schreibweise haben.',
    '„Biber“ hat ein lang gesprochenes i, wird aber mit einfachem i geschrieben.',
    'Biber', 'Wiese', 'Brief'),
  work('Prüfe drei schwierige Schreibstellen.', 'Bäume, Biber, gelb', 'Nutze Ableiten, Nachschlagen und Verlängern.',
    'Baum erklärt äu, das Wörterbuch bestätigt Biber und „gelbe“ macht das b hörbar.',
    'Leite „Bäume“ ab und verlängere „gelb“.', 'Suche „Biber“ im Wörterbuch oder in einer digitalen Wörterliste.', 'Schreibe alle Wörter aus dem Kopf und nenne zu jedem deine Hilfe.'));

unit('D3.09', 'Wörter bilden und nach Bedeutung ordnen', '',
  choice('Welches Adjektiv entsteht aus „Freund“ und „lich“?', 'Wortbildung', 'Hänge die Endung direkt an das Nomen.',
    '„freundlich“ beschreibt zum Beispiel, wie jemand spricht oder handelt.',
    'freundlich', 'Freundschaft', 'befreunden'),
  writing('Bilde aus verschiedenen Wortarten neue Wörter.', 'Mut, schön, lesen', 'Versuche es mit „-ig“, „-heit“ und „-er“.',
    'Aus dem Nomen Mut wird „mutig“, aus dem Adjektiv schön wird „Schönheit“, aus dem Verb lesen wird „Leser“.',
    'Bilde ein Adjektiv aus „Mut“ und je ein Nomen aus „schön“ und „lesen“.', 'Schreibe zu zwei neuen Wörtern passende Sätze.', 'Markiere den alten und den hinzugekommenen Wortteil.'),
  work('Ordne Wörter nach Bewegung und Tempo.', 'schlendern, rennen, flüstern, gehen, sprinten', 'Welche Wörter bedeuten eine Bewegung? Welche davon bedeuten besonders schnelles Laufen?',
    '„gehen“ und „schlendern“ bezeichnen Gehen. „rennen“ und „sprinten“ bezeichnen schnelles Laufen. Flüstern ist eine Art zu sprechen.',
    'Sortiere die Wörter zunächst in Bewegung und Sprechen.', 'Ordne die Bewegungswörter in Gehen und schnelles Laufen.', 'Sage zu „schlendern“ und „sprinten“ je einen Satz, der das Tempo zeigt.'));

unit('D3.10', 'Wortarten, Zeit und Satzbau untersuchen', 'A3.09',
  choice('Welches Wort ist das Adjektiv?', 'Der rote Drachen flog über die Wiese.', 'Ein Adjektiv beschreibt, wie etwas ist.',
    '„rote“ beschreibt den Drachen und ist ein Adjektiv.',
    'rote', 'Drachen', 'flog'),
  work('Untersucht gemeinsam Wortarten und Zeiten.', 'Heute fährt der Bus. Gestern fuhr der Bus.', 'Suche je ein Nomen und ein Verb.',
    '„Bus“ bleibt ein Nomen. Die Verbform wechselt mit der Zeitstufe von „fährt“ zu „fuhr“.',
    'Lest beide Sätze vor und markiert Nomen und Verb.', 'Schreibt einen Satz im Präsens über morgen, zum Beispiel „Morgen fährt der Bus auch.“', 'Besprecht, woran ihr die Zeitstufe erkennt und wie die Verbform heißt.'),
  writing('Stelle Satzteile um und prüfe, was zusammenbleibt.', 'Die kleine Katze schläft auf dem Sessel.', 'Beginne einmal mit „Auf dem Sessel“.',
    '„Auf dem Sessel“ kann gemeinsam an den Satzanfang. „Die kleine Katze“ bleibt ebenfalls zusammen.',
    'Schreibe den Satz auf und schneide ihn in verschiebbare Teile, wenn du Papier hast.', 'Schreibe eine umgestellte Version. Markiere Verb, Nomen und Adjektiv.', 'Lies beide Sätze und prüfe, ob sie dieselbe Situation beschreiben.'));

unit('D4.01', 'Ein Gespräch leiten und Beschlüsse festhalten', 'A4.01 A4.03',
  choice('Mit welchem Satz holst du beide Sichtweisen ins Gespräch?', 'Im Klassenrat geht es um die Frage, ob Laub im Schulgarten liegen bleiben soll.', 'Bitte um einen Grund für beide Wünsche.',
    'Die Frage lädt zu einer fairen Abwägung ein.',
    'Wer erklärt, wozu das Laub bleiben soll und warum andere es wegräumen möchten?', 'Wir stimmen ab, bevor jemand einen Grund nennt.', 'Es gibt nur eine richtige Meinung.'),
  writing('Führt einen Klassenrat zum Laub im Schulgarten.', 'Unter einer Hecke kann Laub Tieren Schutz bieten. Auf dem nassen Gehweg kann Laub rutschig sein.', 'Vergleicht die Bedürfnisse von Tieren und Menschen. Haltet die Ortsangaben fest.',
    'Eine mögliche Lösung lässt das Laub unter der Hecke und macht den Gehweg frei.',
    'Hört die zwei Aussagen und fasst sie mit eigenen Worten zusammen.', 'Vertretet erst den Wunsch nach einem sicheren Weg und dann den Wunsch nach einem geschützten Platz für Tiere.', 'Einigt euch auf einen Beschluss und schreibt auf, wo wer etwas tun soll.'),
  work('Übt, eine Regel im Gespräch freundlich einzufordern.', 'Jemand unterbricht einen Beitrag über ein Wassersparprojekt.', 'Bitte um das Ende des Beitrags und wiederhole einen wichtigen Punkt.',
    'Eine ruhige Bitte schützt das Rederecht. Die Zusammenfassung zeigt, was ihr gehört habt.',
    'Spielt die Szene mit einem unterbrochenen Beitrag.', 'Bitte die Runde um Ruhe und gib der Person das Wort zurück.', 'Fasse den Beitrag zusammen und lass die Person prüfen, ob du ihn richtig verstanden hast.'));

unit('D4.02', 'Etwas erklären und auf Fragen eingehen', 'A4.02',
  choice('Welche Aussage trennt Beobachtung und Erklärung am klarsten?', 'Nach einem Regenschauer siehst du Wasserperlen auf einem Blatt.', 'Sage zuerst, was du siehst. Kennzeichne deine Vermutung.',
    'Der erste Satz nennt die Beobachtung. „Ich vermute“ kündigt die Erklärung an.',
    'Auf dem Blatt sehe ich Perlen. Ich vermute, dass es Regentropfen sind.', 'Das Blatt hat sicher Wasser ausgeschwitzt.', 'Das Wetter ist halt so.'),
  work('Berichte einer jüngeren Gruppe über eine eigene Beobachtung.', 'Beobachte einen Schatten, einen Gegenstand im Wind oder Wasser auf einem Blatt.', 'Ordne: Was sah ich? Wann oder wo? Was vermute ich?',
    'Eine klare Gliederung, verständliche Wörter und gezielte Gesten helfen deinem Publikum.',
    'Berichte in Standardsprache und zeige mit einer Geste, was du meinst.', 'Lass dir eine Frage stellen und kläre einen Fachbegriff mit einem Beispiel.', 'Bitte die Zuhörenden, die Beobachtung und die Vermutung getrennt zu wiederholen.'),
  work('Spielt ein kurzes Interview nach deiner Präsentation.', 'Eine Person ist Gast, eine berichtet von einer Beobachtung.', 'Stelle eine offene Frage, etwa „Woran hast du das erkannt?“',
    'Frage und Antwort geben dem Publikum zusätzliche, verständliche Einzelheiten.',
    'Tragt eine Beobachtung in zwei bis drei Sätzen vor.', 'Stellt eine Nachfrage und beantwortet sie sachlich und deutlich.', 'Tauscht die Rollen und besprecht, ob Stimme und Gesten zum Publikum passten.'));

unit('D4.03', 'Gezielt lesen und Wörter klären', 'A4.04',
  choice('Welche Haltestelle brauchst du für den frühesten Bus nach 14 Uhr zum Stadtpark?', 'Aushang\n13:55 Bahnhof → Stadtpark\n14:10 Schule → Sportplatz\n14:20 Hauptplatz → Stadtpark', 'Suche erst nach dem Ziel, dann nach der Zeit.',
    'Der Bus ab Hauptplatz fährt nach 14 Uhr zum Stadtpark.',
    'Hauptplatz', 'Schule', 'Bahnhof'),
  work('Suche schnell eine Lösung und prüfe sie genau.', 'Hinweis am Naturpfad\nRoute A: 25 Minuten, mit Stufen\nRoute B: 40 Minuten, barrierefrei und stufenlos\nRoute C: 15 Minuten, derzeit gesperrt', 'Deine Gruppe braucht einen Weg ohne Stufen.',
    'Route B erfüllt die Bedingung. „Barrierefrei“ wird hier durch „stufenlos“ konkretisiert.',
    'Überfliege den Text und markiere, welche Route ohne Stufen auskommt.', 'Lies ihre Zeile genau. Schlage „barrierefrei“ analog oder digital nach.', 'Erkläre das Wort in eigenen Worten und nenne die passende Route mit Dauer.'),
  work('Erweitere deinen Wortschatz beim Lesen.', 'Der Boden ist durchlässig. Regenwasser kann durch kleine Lücken nach unten sickern.', 'Nutze den zweiten Satz, bevor du nachschlägst.',
    'Ein Nachbarsatz kann ein unbekanntes Wort erklären. Ein Wörterbuch kann deine Deutung bestätigen.',
    'Erkläre „durchlässig“ mithilfe des zweiten Satzes.', 'Vergleiche deine Erklärung mit einem Wörterbuch oder einer digitalen Wörterliste.', 'Schreibe einen Beispielsatz über einen anderen durchlässigen Stoff.'));

unit('D4.04', 'Textgattungen vergleichen und Bücher besprechen', 'A4.05 A4.10',
  choice('Welches Merkmal zeigt, dass dieser Text eine Anleitung ist?', 'Lege die Bohnen über Nacht in Wasser. Pflanze sie am nächsten Morgen in Erde.', 'Welche Wirkung haben „Lege“ und „Pflanze“?',
    'Die Aufforderungen geben in einer Reihenfolge an, was du tun sollst.',
    'Er fordert in zwei Schritten zu einer Handlung auf.', 'Er reimt sich in jeder Zeile.', 'Er erzählt von Gefühlen einer erfundenen Figur.'),
  work('Führt ein Literaturgespräch und spielt eine Szene.', 'Wählt eine kurze Szene aus einem Kinderbuch oder einer digitalen Geschichte.', 'Wählt eine Stelle, an der sich eine Figur entscheiden muss.',
    'Ein Textbeleg macht verständlich, warum du eine Figur oder Geschichte so einschätzt.',
    'Lest die Stelle, verteilt die Rollen und spielt die Entscheidung mit einem passenden Geräusch nach.', 'Stellt euch Fragen zur Figur und belegt eure Antworten mit Textstellen.', 'Nennt, wem ihr die Geschichte empfehlen würdet und was eure Empfehlung begründet.'),
  work('Vergleiche eine Buchseite und eine digitale Empfehlung.', 'Auf einer Buchseite steht eine Geschichte. In einem kurzen erfundenen Video wirbt jemand dafür und blendet „Gratis lesen! Gib deine Adresse ein“ ein.', 'Überlege, was Ton und Bilder hinzufügen und welche Daten die Empfehlung verlangt.',
    'Digitale Empfehlungen können auf Bücher aufmerksam machen. Persönliche Daten solltest du nur mit einer vertrauten erwachsenen Person und bei einem guten Grund angeben.',
    'Beschreibe eine Erfahrung mit Geschichten im Buch oder am Bildschirm.', 'Vergleiche, woran du den Erzähltext und die Werbung erkennst und wie ihr Ton und ihre Bilder wirken.', 'Erkläre einen Vorteil digitaler Empfehlungen und begründe, was du bei der Adressfrage tust.'));

unit('D4.05', 'Aus Quellen einen Text für einen klaren Zweck schreiben', 'A4.06',
  choice('Welche Angabe eignet sich für einen Infotext über den Bibliotheksbesuch?', 'Quelle A, Aushang: „Heute von 14 bis 17 Uhr geöffnet.“\nQuelle B, Comic: „Hier wohnen geheime Bücherdrachen!“', 'Überlege, welche Quelle eine nachprüfbare Angabe zu heute macht.',
    'Die Öffnungszeit stammt aus dem Aushang und passt zum Zweck des Infotextes.',
    'Die Bibliothek hat heute von 14 bis 17 Uhr geöffnet.', 'In der Bibliothek wohnen heimlich Drachen.', 'Die Bibliothek ist um 18 Uhr offen.'),
  writing('Schreibe einen Infotext über ein Angebot, das dich interessiert.', 'Du kannst etwa eine Bibliothek, einen Sportplatz oder eine Ausstellung wählen.', 'Nutze zwei Quellen, zum Beispiel einen Aushang und eine Auskunft.',
    'Ein guter Infotext beantwortet Fragen deiner Lesenden und macht deutlich, woher die Angaben kommen.',
    'Sammle aus zwei Quellen zum Beispiel Ort, Zeit und eine Besonderheit. Notiere die Quellen.', 'Ordne die Angaben und schreibe für ein Kind aus einer anderen Klasse.', 'Prüfe, ob jede Sachangabe aus einer Quelle stammt und ob dein Text die wichtigsten Fragen beantwortet.'),
  writing('Verwandle eine sachliche Notiz in eine kreative Einladung.', '„Freitag, 15 Uhr, Schulhof. Wir tauschen Kinderbücher.“', 'Du kannst mit einer Frage oder einem kurzen Bild beginnen.',
    'Eine Einladung darf Neugier wecken. Sie braucht auch die verlässlichen Angaben aus der Notiz.',
    'Überlege, wen du einladen willst und welches Sprachmittel passt.', 'Schreibe die Einladung mit einem erfundenen Einstieg.', 'Prüfe, ob Ort, Zeit und Anlass stimmen und zur Einladung passen.'));

unit('D4.06', 'Texte nach Kriterien prüfen und verbessern', 'A4.07',
  choice('Welche Fassung erklärt jüngeren Kindern den ersten Schritt genauer?', 'Es geht um das Bauen eines Windrads aus einem quadratischen Blatt.', 'Die Kinder brauchen einen sichtbaren Anfang und die Richtung der Falte.',
    'Die genaue Fassung nennt das Material und beschreibt, welche Ecken zusammenkommen.',
    'Lege das quadratische Blatt vor dich und falte eine Ecke zur gegenüberliegenden Ecke.', 'Falte es richtig.', 'Mach einfach das Gleiche wie immer.'),
  writing('Überarbeite eine Ankündigung und begründe deine Änderungen.', '„Wir treffen uns dann beim Eingang, die Ausstelung hat Vogelstimmen und Fotos von Vögeln. Das dauert.“\nZusatzinfo: Freitag um 10 Uhr, Haupteingang, 45 Minuten.', 'Prüfe zuerst fehlende Angaben, dann Satzgrenzen und Schreibweisen.',
    '„Vogelstimmen und Fotos von Vögeln“ nennt anschauliche Einzelheiten. Genaue Treffpunkt- und Zeitangaben helfen beim Planen.',
    'Markiere die anschauliche Stelle und benenne, was gut gelingt.', 'Ergänze die Informationen und prüfe „Ausstellung“ mit einer Nachschlagehilfe.', 'Vergleiche beide Fassungen. Übernimm ein Merkmal der gelungenen Stelle in eine weitere Ankündigung.'),
  work('Prüfe einen eigenen Text in zwei Durchgängen.', 'Wähle eine Nachricht oder einen Sachtext aus deinem Heft oder am Bildschirm.', 'Lies beim ersten Mal aus Sicht der Zielgruppe. Prüfe danach einzelne Sätze und Wörter.',
    'Verschiedene Durchgänge helfen, Inhalt und Schreibweisen gründlich zu prüfen.',
    'Markiere eine gelungene Textstelle und eine Stelle, die noch unklar ist.', 'Überarbeite die unklare Stelle. Nutze bei Unsicherheit ein Wörterbuch oder die Korrekturhilfe.', 'Lies beide Fassungen vor und nenne das Merkmal, das du beim nächsten Text wieder nutzen willst.'));

unit('D4.07', 'Schreibweisen aus bekannten Formen ableiten', 'A4.08',
  choice('Welche bekannte Wortform erklärt das g in „Weg“?', '', 'Suche eine Form, in der du das g deutlich hörst.',
    'In „Wege“ hörst du das g zwischen den Selbstlauten.',
    'Wege', 'weggehen', 'Wetter'),
  writing('Arbeite mit zusammengesetzten und verwandten Wörtern.', 'Weg, Wege, Waldweg, Waldwege, Fußweg', 'Trenne bei zusammengesetzten Wörtern den ersten Teil von „Weg“. Nutze die Mehrzahl.',
    'Bei „Wege“ bleibt das g hörbar. Es wird auch in „Weg“, „Waldweg“ und „Fußweg“ geschrieben.',
    'Schreibe die Wörter und zerlege die Zusammensetzungen.', 'Bilde die Mehrzahl von „Fußweg“ und beschreibe die Schreibstrategie.', 'Schreibe drei Wörter aus dem Kopf und markiere in jedem das g.'),
  choice('Welche Form kommt von „laufen“?', '„Heute … Anni zur Schule.“', 'In einer verwandten Form kann aus au ein äu werden.',
    '„läuft“ gehört zu „laufen“ und wird mit äu geschrieben.', 'läuft', 'leuft', 'laufst'));

unit('D4.08', 'Rechtschreibstrategien erklären und prüfen', '',
  choice('Welche Strategie zeigt, warum „kräftig“ ein ä hat?', '', 'Suche die verwandte Grundform.',
    '„kräftig“ kommt von „Kraft“. Das a in Kraft hilft beim Ableiten des ä.',
    'Ableiten von „Kraft“.', 'Nach Silbenzahl schreiben.', 'Den Endbuchstaben verlängern.'),
  work('Wähle für jedes Wort eine passende Hilfe.', 'kräftig, Laub, Fahrrad, Maschine', 'Versuche ableiten, verlängern, zerlegen oder nachschlagen.',
    'Kraft hilft bei kräftig, „des Laubes“ bei Laub, Fahr + Rad bei Fahrrad. Maschine ist ein Merkwort mit langem i in der Schreibung „i“.',
    'Ordne jedem Wort eine Strategie zu und sage, welche Stelle sie klärt.', 'Schlage „Maschine“ im Wörterbuch oder einem digitalen Wörterbuch nach.', 'Schreibe alle vier Wörter aus dem Kopf und begründe jede schwierige Stelle.'),
  writing('Prüfe einen Korrekturvorschlag mit einer zweiten Hilfe.', '„Die Katze rast auf den weichen Tepich.“ Eine Korrekturhilfe schlägt „Teppich“ vor.', 'Sag das Wort. Achte auf das kurze e und schlage den vorgeschlagenen Eintrag nach.',
    '„Teppich“ wird mit pp geschrieben. Das kurze betonte e und das Wörterbuch helfen bei der Prüfung.',
    'Schreibe den Satz in der verbesserten Form.', 'Vergleiche „Teppich“ mit dem Wörterbucheintrag.', 'Begründe in einem weiteren Satz, warum du den Vorschlag übernommen hast.'));

unit('D4.09', 'Zusammensetzungen und genaue Bedeutungen nutzen', '',
  choice('Welches Wort passt am besten?', 'Die Kinder bewegen sich auf Zehenspitzen durch den Gang, damit niemand sie hört.', 'Das Verb soll die leise Bewegung zeigen.',
    '„schleichen“ bedeutet hier, sich leise und vorsichtig zu bewegen.',
    'schleichen', 'spazieren', 'stampfen'),
  choice('Welches Wort bezeichnet einen Becher für Zahnputzsachen?', '', 'Das letzte Wort sagt, um welchen Gegenstand es geht.',
    'Ein Zahnputzbecher ist ein Becher, den man beim Zähneputzen benutzt.',
    'Zahnputzbecher', 'Becherzahn', 'Zahnbürste'),
  writing('Bilde Zusammensetzungen und wähle genaue Verben.', 'Schule, Garten, Klasse, Tür; flüstern, murmeln, rufen', 'Eine „Schultür“ ist eine Tür an einer Schule. „Murmeln“ kann leises, undeutliches Sprechen meinen.',
    'Die Zusammensetzung benennt den Gegenstand genauer. Ein treffendes Verb lässt die Stimme hörbar werden.',
    'Bilde drei Wörter mit „Tür“ am Ende und erkläre, wozu jede Tür gehört.', 'Schreibe zwei Sätze mit unterschiedlichen Sprechverben.', 'Begründe, welches Verb zu einem leise weitergegebenen Geheimnis passt.'));

unit('D4.10', 'Zeitformen, direkte Rede und Satzglieder', 'A4.09',
  choice('Welches Satzglied beantwortet die Frage „Wem gibt Mira das Buch?“', 'Gestern gab Mira ihrem Bruder das Buch.', 'Frage im Satz nach „wem“.',
    '„ihrem Bruder“ ist das Dativobjekt. Es antwortet auf „wem?“',
    'ihrem Bruder', 'Gestern', 'das Buch'),
  choice('Welcher Satz steht im Perfekt?', '', 'Suche eine Form mit „hat“ oder „ist“ und einem weiteren Verbteil.',
    '„hat gelesen“ ist die Perfektform des Verbs „lesen“.', 'Lea hat gelesen.', 'Lea liest.', 'Lea las.'),
  writing('Schreibe direkte Rede und untersuche Satzglieder.', 'Mira gab ihrem Bruder ein Buch. Sie sagte, dass er darin lesen dürfe.', 'Beginne die Rede mit „Mira sagte:“ und verwende Anführungszeichen. Danach kannst du mit „Wer?“, „Was?“ und „Wem?“ fragen.',
    'Eine mögliche Fassung lautet: Mira sagte: „Du darfst darin lesen.“ In „Mira gab ihrem Bruder ein Buch“ ist „Mira“ das Subjekt, „gab“ das Prädikat, „ihrem Bruder“ das Dativobjekt und „ein Buch“ das Akkusativobjekt.',
    'Schreibe, was Mira wörtlich sagen könnte, mit passender Zeichensetzung.', 'Schreibe den ersten Satz im Präsens und im Perfekt. Unterstreiche beide Teile des Prädikats im Perfekt.', 'Lies die Sätze vor und prüfe Subjekt, Prädikat und beide Objekte mit den Frageproben.'));

const output = new URL('../assets/curriculum/german.json', import.meta.url);
writeFileSync(output, JSON.stringify(curriculum, null, 2) + '\n');
