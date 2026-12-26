// Project-authored additions retain the source version and explicit review state.
export function extendCatalog(output) {
  const language = id => output.language.find(task => task.id === id);
  const window = language('reading-window');
  window.tiles[0].label = 'Damit keine weiteren Tropfen auf den Sessel fallen';
  window.validation.sequence[0] = window.tiles[0].label;
  language('spelling-street').hint = 'Sprich das Wort langsam. Nach einem langen a hörst du hier ein stimmloses s. Welche Schreibung passt dazu?';
  language('words-rabbit').hint = 'Sprich das Wort in zwei Teilen. Welchen hörst du zuerst?';
  Object.assign(language('instruction-colors'), {
    hint: 'Suche „zuerst“ und „danach“. Achte bei jedem Schritt auf die Anzahl und die Farbe.',
    example: 'Lege zuerst vier grüne Steine in einen Becher und dann einen roten dazu. Der grüne Schritt kommt vor dem roten.',
  });
  const plainPrompts = {
    'syllables-flower': 'Sag Blume langsam. Leg die Silben der Reihe nach.',
    'syllables-table': 'Sag Tafel langsam. Leg die Silben der Reihe nach.',
    'words-door': 'Welche zwei Wörter stecken in Haustür? Leg sie der Reihe nach.',
    'words-january': 'Wie heißt der erste Monat im Jahr?',
    'sentences-actions': 'Mia liest. Amir malt. Mach daraus einen Satz mit „und“. Du kannst mit Mia oder Amir anfangen.',
    'sentences-question': 'Welches Zeichen gehört ans Ende der Frage?',
    'instruction-colors': 'Was kommt zuerst? Was kommt dann? Achte auf Zahl, Farbe und Schachtel.',
    'instruction-marbles': 'Was macht Mia zuerst? Was kommt dann? Leg die Schritte der Reihe nach.',
    'instruction-plant': 'Leg die drei Schritte der Reihe nach. Schau im Text nach.',
    'spelling-street': 'Was fehlt in „Stra_e“? Wähle den passenden Baustein.',
    'spelling-effort': 'Das Bastelprojekt war sehr ____. Welches Wort passt?',
    'grammar-wind': 'Was tut der Wind? Wähle das Wort, das es sagt.',
    'stories-note': 'Leg die drei Sätze so, dass eine Geschichte entsteht.',
  };
  for (const [id, prompt] of Object.entries(plainPrompts)) language(id).prompt = prompt;
  language('grammar-wind').title = 'Was tut der Wind?';
  language('grammar-wind').hint = 'Lies den Satz langsam. Dir hilft die Frage: Was macht der Wind?';
  language('sentences-actions').hint = 'Wer liest? Wer malt? Leg zuerst einen der beiden kurzen Sätze.';
  const graph = output.graph;
  graph.competencies.push({...graph.competencies.find(item=>item.id==='language.grapheme.recognition'),
    id:'language.sound.comparison',label:'Gesprochene Wörter mit Schriftbild vergleichen',objective:'language.sound.comparison',mechanic:'compare'});
  graph.relations.push({from:'language.sound.comparison',to:'language.grapheme.recognition',type:'related'});
  function tiles(id, grade, kind, competency, title, prompt, labels, sequence, hint, example, context, transfer = false) {
    output.language.push({id,grade,kind,competency,locale:'de-AT',version:'1',review:'provisional',
      sources:['at-primary-german'],usage:'original-native-material',
      tiles:labels.map((label,i)=>({id:'tile-'+(i+1),label})),title,context,prompt,
      validation:{strategy:'exact',sequence},hint,example,...(transfer ? {transfer:true} : {})});
  }
  tiles('sounds-rhyme',1,'sounds','language.sound.comparison','Reime entdecken',
    'Sprecht Haus und alle Wörter gemeinsam laut. Was reimt sich auf Haus?',
    ['Hund','Maus','Baum'],['Maus'],'Hör auf das Ende. Bei Reimen klingt es gleich.',
    'Hut und Mut klingen ab dem u gleich.');
  tiles('sounds-start',1,'sounds','language.sound.comparison','Anlaute vergleichen',
    'Sprecht Mama und die Wörter gemeinsam laut. Welches Wort beginnt mit demselben Laut wie Mama?',
    ['Rose','Sonne','Mond'],['Mond'],'Höre auf den allerersten Laut.','Lama und Lampe beginnen mit demselben Laut.');
  tiles('segment-rose',1,'syllables','language.syllable.segmentation','Rose zerlegen',
    'Sprich Rose langsam. Wähle die beiden Silben von links nach rechts.',
    ['se','s','R','Ro','e'],['Ro','se'],'Klatsche bei jedem gesprochenen Teil einmal.','Bei Lupe klatschst du bei Lu und bei pe.');
  output.number.push({id:'represent-405',competency:'place-value',kind:'place',value:405,part:1,range:1000,transfer:false});
  for(const [amount,part,range,grade,id,noun] of [
    [16,6,20,2,'balls','Bälle'],[36,30,100,2,'beads','Perlen'],[420,400,1000,3,'cards','Karten'],
  ]){
    const number={id:'split-'+amount,competency:'decomposition',kind:'decomposition',value:amount,part,range,transfer:false};
    output.number.push(number);
    const sequence=[amount+' '+noun+' bereitlegen',part+' '+noun+' wegnehmen','Übrige '+noun+' zählen'];
    const target='instruction-'+id;
    const competency='language.instruction.sequencing';
    tiles(target,grade,'instructions',competency,noun+' verschenken','Ordne die Schritte der Geschichte.',
      [sequence[1],part+' '+noun+' dazulegen',sequence[2],sequence[0]],sequence,
      'Was hat Kim am Anfang? Wird es beim Verschenken mehr oder weniger?',
      'Wer drei Nüsse hat und eine verschenkt, nimmt eine Nuss weg.',
      'Kim hat '+amount+' '+noun+'. Kim verschenkt '+part+' davon. Wie viele '+noun+' bleiben übrig?');
    output.workshopLinks.push({id:'read-'+id,type:'supports',number:{taskId:number.id,range,competency:number.competency},
      language:{taskId:target,competency},review:'provisional'});
  }

  tiles('instruction-pencil', 1, 'instructions', 'language.instruction.sequencing', 'Mit dem Stift zeichnen',
    'Wähle die beiden Dinge, die du tun sollst. Leg sie der Reihe nach.',
    ['Einen Kreis malen', 'Den Becher wegräumen', 'Den Stift nehmen'],
    ['Den Stift nehmen', 'Einen Kreis malen'],
    'Suche die zwei Dinge, die du tun sollst. Der Satz über den Becher sagt dir nur, wo er steht.',
    '„Das Heft liegt da. Hol den Block.“ Nur der zweite Satz sagt, was du tun sollst.',
    'Nimm zuerst den Stift. Neben dir steht ein Becher. Male dann einen Kreis.');

  tiles('sounds-fish', 1, 'sounds', 'language.sound.comparison', 'Was reimt sich auf Fisch?',
    'Lies oder sprich die Wörter. Welches Wort reimt sich auf Fisch?',
    ['Tisch', 'Tasche', 'Schiff'], ['Tisch'],
    'Hör auf den Wortteil ab dem i. Welches Wort hat denselben Klang am Ende?',
    'Dose und Rose reimen sich. Beide enden auf denselben Klang.');
  tiles('sounds-lamp', 1, 'sounds', 'language.sound.comparison', 'Der erste Laut von Lampe',
    'Lies oder sprich die Wörter. Welches Wort beginnt mit demselben Laut wie Lampe?',
    ['Apfel', 'Tasse', 'Löffel'], ['Löffel'],
    'Sprich Lampe langsam. Hör nur auf den ersten Laut.',
    'Nase und Nuss beginnen mit demselben Laut.');
  tiles('syllables-banana', 1, 'syllables', 'language.syllable.segmentation', 'Banane in Silben',
    'Sprich Banane langsam. Leg die drei Silben der Reihe nach.',
    ['ne', 'an', 'Ba', 'na', 'e'], ['Ba', 'na', 'ne'],
    'Klatsche bei jedem gesprochenen Teil einmal. Leg zuerst die Silbe mit dem großen Anfangsbuchstaben.',
    'Bei Schokolade klatschst du bei Scho, ko, la und de.');

  tiles('syllables-tomato', 2, 'syllables', 'language.syllable.segmentation', 'Tomate in Silben',
    'Leg die Silben von Tomate der Reihe nach.',
    ['ma', 'T', 'te', 'To', 'om'], ['To', 'ma', 'te'],
    'Sprich Tomate langsam und klatsche bei jeder Silbe einmal.',
    'Melone besteht aus Me, lo und ne.', undefined, true);
  tiles('words-bookshelf', 2, 'words', 'language.word.formation', 'Zwei Teile im Bücherregal',
    'Leg die beiden Wortteile von Bücherregal der Reihe nach.',
    ['Regal', 'Buch', 'Bücher', 'Räder'], ['Bücher', 'Regal'],
    'Denk an ein Regal mit vielen Büchern. Lies das zusammengesetzte Wort von links nach rechts.',
    'Schuhregal besteht aus Schuh und Regal.');
  tiles('instruction-postcard', 2, 'instructions', 'language.instruction.sequencing', 'Eine Karte basteln',
    'Welche Schritte stehen im Auftrag? Leg sie der Reihe nach.',
    ['Einen Stern auf die Vorderseite malen', 'Das Papier in der Mitte falten', 'Den Namen auf die Rückseite schreiben', 'Das Papier in zwei Stücke schneiden'],
    ['Das Papier in der Mitte falten', 'Einen Stern auf die Vorderseite malen', 'Den Namen auf die Rückseite schreiben'],
    'Achte auf „zuerst“, „dann“ und „zum Schluss“. Schau auch nach, auf welche Seite du etwas malen oder schreiben sollst.',
    'Wenn du zuerst einen Kreis zeichnest und danach einen Punkt hineinmalst, kommt der Kreis vor dem Punkt.',
    'Falte das Papier zuerst in der Mitte. Male dann einen Stern auf die Vorderseite. Schreib zum Schluss deinen Namen auf die Rückseite.');

  tiles('grammar-reads', 3, 'grammar', 'language.grammar.word_classes', 'Was tut Kim?',
    'Wähle das Tätigkeitswort im Satz.',
    ['liest', 'Pause', 'Buch'], ['liest'],
    'Frag: Was macht Kim nach der Pause?',
    'In „Amir schreibt einen Brief“ sagt „schreibt“, was Amir tut.',
    'Nach der Pause liest Kim ein Buch.');
  tiles('spelling-letter', 3, 'spelling', 'language.spelling.strategies', 'Ein langes i',
    'Was fehlt in „Br_f“? Wähle den passenden Baustein.',
    ['i', 'ih', 'ie'], ['ie'],
    'Sprich das Wort langsam. Du hörst ein langes i. In vielen Wörtern steht dafür „ie“.',
    'In „Wiese“ wird der lange i-Laut mit „ie“ geschrieben.',
    'Mia schreibt Amir einen Br_f.');
  tiles('instruction-heading', 3, 'instructions', 'language.instruction.sequencing', 'Eine Seite im Heft vorbereiten',
    'Bringe die drei Schritte in die Reihenfolge, in der du sie ausführen sollst.',
    ['Das Datum eintragen', 'Einen Strich unter das Datum ziehen', 'Die Überschrift schreiben', 'Den Strich über die Überschrift ziehen'],
    ['Die Überschrift schreiben', 'Das Datum eintragen', 'Einen Strich unter das Datum ziehen'],
    'Bei „Bevor du …“ wird der Schritt, der später kommt, zuerst genannt. Welcher Schritt muss also vor dem Datum fertig sein?',
    '„Bevor du zeichnest, spitze den Stift“ heißt: Spitze den Stift zuerst und zeichne danach.',
    'Bevor du das Datum einträgst, schreibst du die Überschrift. Zieh danach einen Strich unter das Datum.', true);

  tiles('grammar-carries', 4, 'grammar', 'language.grammar.word_classes', 'Eine Form von „tragen“',
    'Welches Wort aus dem Satz ist eine Form des Verbs „tragen“?',
    ['Korb', 'trägt', 'Garten'], ['trägt'],
    'Vergleiche, was eine Person tut und was mehrere Personen tun. Der Vokal kann sich ändern.',
    '„Du fährst“ und „wir fahren“ sind Formen desselben Verbs.',
    'Amira trägt den Korb durch den Garten.');
  tiles('spelling-basket', 4, 'spelling', 'language.spelling.strategies', 'Den Wortstamm verlängern',
    'Was fehlt in „Kor_“? Ergänze den letzten Buchstaben.',
    ['b', 'p', 'd'], ['b'],
    'Bilde die Mehrzahl. Welchen Laut hörst du in der Mehrzahl direkt vor dem e?',
    'Bei „Rad“ hilft „Räder“. In der Mehrzahl hörst du das d deutlich.',
    'Amira trägt einen Kor_ in den Garten.', true);
  tiles('reading-side-door', 4, 'reading', 'language.reading.comprehension', 'Der richtige Eingang',
    'Welchen Weg soll Noah heute nehmen?',
    ['Durch den Haupteingang zum Turnsaal', 'Durch das rote Tor auf den Sportplatz', 'Am Schulgarten vorbei zum Seiteneingang'],
    ['Am Schulgarten vorbei zum Seiteneingang'],
    'Suche den Hinweis für heute. Lies danach, wie Noah zu diesem Eingang kommt.',
    'Wenn am Dienstag die vordere Tür gesperrt ist und ein Schild auf die Hintertür zeigt, gehst du am Dienstag zur Hintertür.',
    'Noah geht zum Turnsaal. Sonst nimmt er den Haupteingang. Heute wird dort der Boden repariert. Auf einem Schild steht: „Zum Seiteneingang am Schulgarten vorbeigehen.“ Das rote Tor führt zum Sportplatz.', true);
}
