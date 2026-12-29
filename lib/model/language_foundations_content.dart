import 'foundation_variety.dart';
import 'language_foundations.dart';

abstract final class LanguageFoundationsContent {
  static List<FoundationExercise> forTopic(FoundationTopic topic, int grade) =>
      (grade <= 2 ? _early : _extended)
          .where((exercise) => exercise.topic == topic)
          .followedBy(FoundationVariety.more(topic, grade <= 2))
          .toList(growable: false);

  static const _early = [
    FoundationExercise(
      id: 'initial-b',
      topic: FoundationTopic.sounds,
      instruction: 'Sprich das ganze Wort. Hör besonders auf den Anfang.',
      passage: 'Birne.',
      cards: [(text: 'Birne', picture: null)],
      question: 'Welches Wort beginnt so wie „Birne“?',
      options: ['Blume', 'Fisch', 'Tür'],
      answerIndex: 0,
      hint: 'Sprich die Wörter langsam. Achte darauf, was deine Lippen am Anfang tun.',
      explanation: 'Birne und Blume beginnen mit demselben Laut. Bei beiden Wörtern öffnen sich die Lippen am Anfang kurz.',
    ),
    FoundationExercise(
      id: 'end-m',
      topic: FoundationTopic.sounds,
      instruction: 'Sag das ganze Wort langsam. Achte auf den letzten Laut.',
      passage: 'Baum.',
      cards: [(text: 'Baum', picture: FoundationPicture.tree)],
      question: 'Welches Wort endet so wie „Baum“?',
      options: ['Topf', 'Arm', 'Ball'],
      answerIndex: 1,
      hint: 'Sag das Wort noch einmal und spüre, wann sich am Ende deine Lippen schließen.',
      explanation: 'Baum und Arm enden mit demselben Laut. Die Lippen sind am Ende geschlossen.',
    ),
    FoundationExercise(
      id: 'clap-kiwi',
      topic: FoundationTopic.syllables,
      instruction: 'Sprich das Wort und klatsche zu jedem Sprechteil einmal.',
      passage: 'Kiwi.',
      cards: [(text: 'Kiwi', picture: null)],
      question: 'Wie oft klatschst du bei „Kiwi“?',
      options: ['Einmal.', 'Dreimal.', 'Zweimal.'],
      answerIndex: 2,
      hint: 'Sprich das Wort in einem ruhigen Takt. Klatsche bei jedem neuen Sprechteil.',
      explanation: 'Kiwi hat zwei Silben. Du kannst zweimal klatschen: zuerst bei „Ki“ und dann bei „wi“.',
    ),
    FoundationExercise(
      id: 'clap-schokolade',
      topic: FoundationTopic.syllables,
      instruction:
          'Sprich langsam. Zähle für jeden Sprechteil mit einem Finger mit.',
      passage: 'Schokolade.',
      cards: [(text: 'Schokolade', picture: null)],
      question: 'Wie viele Sprechteile hörst du in „Schokolade“?',
      options: ['Vier.', 'Zwei.', 'Drei.'],
      answerIndex: 0,
      hint: 'Sprich das ganze Wort noch einmal gleichmäßig und klopfe mit.',
      explanation: 'Schokolade hat vier Sprechsilben. Du klopfst bei „Scho“, „ko“, „la“ und „de“.',
    ),
    FoundationExercise(
      id: 'word-family-back',
      topic: FoundationTopic.wordFamilies,
      instruction:
          'Sag das Wort. Suche danach ein Wort, in dem derselbe Teil steckt.',
      passage: 'backen.',
      cards: [(text: 'backen', picture: null)],
      question: 'Welches Wort gehört zu „backen“?',
      options: ['Mehl', 'Backofen', 'Brot'],
      answerIndex: 1,
      hint: 'Alle Wörter passen zur Küche. Suche das Wort, in dem ein Teil gleich klingt.',
      explanation: 'In backen und Backofen steckt derselbe Wortteil. Mehl und Brot passen zum Thema, gehören aber zu anderen Wortfamilien.',
    ),
    FoundationExercise(
      id: 'word-family-sing',
      topic: FoundationTopic.wordFamilies,
      instruction:
          'Suche den Wortteil, der in „singen“ und „mitsingen“ vorkommt.',
      passage: 'singen. mitsingen.',
      cards: [
        (text: 'singen', picture: null),
        (text: 'mitsingen', picture: null),
      ],
      question: 'Welches Wort passt auch in diese Wortfamilie?',
      options: ['Musik', 'hören', 'vorsingen'],
      answerIndex: 2,
      hint: 'Sprich die Wörter. Höre darauf, ob der gemeinsame Klang vorkommt.',
      explanation:
          'Singen, mitsingen und vorsingen haben den Wortstamm sing gemeinsam.',
    ),
    FoundationExercise(
      id: 'listen-place',
      topic: FoundationTopic.listening,
      instruction: 'Hör auf den Ort oder schau dir die Lesekarten an.',
      passage:
          'Auf dem Sessel liegt ein Buch. Der Rucksack steht neben der Tür.',
      cards: [
        (
          text: 'Auf dem Sessel liegt ein Buch.',
          picture: FoundationPicture.chair,
        ),
        (
          text: 'Der Rucksack steht neben der Tür.',
          picture: FoundationPicture.door,
        ),
      ],
      question: 'Wo steht der Rucksack?',
      options: ['Neben der Tür.', 'Auf dem Sessel.', 'Unter dem Sessel.'],
      answerIndex: 0,
      hint: 'Hör oder lies noch einmal. Suche den Satz, in dem der Rucksack vorkommt.',
      explanation: 'Der zweite Satz sagt, dass der Rucksack neben der Tür steht. Auf dem Sessel liegt das Buch.',
    ),
    FoundationExercise(
      id: 'listen-after',
      topic: FoundationTopic.listening,
      instruction: 'Achte darauf, was zuerst und was danach passiert.',
      passage: 'Lio holt den Schirm. Dann geht er hinaus.',
      cards: [
        (text: 'Lio holt den Schirm.', picture: FoundationPicture.umbrella),
        (text: 'Dann geht er hinaus.', picture: FoundationPicture.door),
      ],
      question: 'Was macht Lio, bevor er hinausgeht?',
      options: [
        'Er schließt ein Fenster.',
        'Er holt den Schirm.',
        'Er zieht die Schuhe aus.',
      ],
      answerIndex: 1,
      hint: 'Das Wort „dann“ hilft dir. Suche, was vor „dann“ passiert.',
      explanation: 'Lio holt zuerst den Schirm. Erst danach geht er hinaus.',
    ),
  ];

  static const _extended = [
    FoundationExercise(
      id: 'initial-sch',
      topic: FoundationTopic.sounds,
      instruction: 'Sprich das ganze Wort. Hör auf den Beginn und achte darauf, wie er geschrieben wird.',
      passage: 'Schnecke.',
      cards: [(text: 'Schnecke', picture: null)],
      question: 'Welches Wort beginnt mit demselben Laut wie „Schnecke“?',
      options: ['Kiesel', 'Sonne', 'Schwan'],
      answerIndex: 2,
      hint: 'Sprich die Wörter langsam. Schau danach, welche Buchstaben zusammengehören.',
      explanation: 'Schnecke und Schwan beginnen mit demselben Laut. In beiden Wörtern schreiben wir dafür drei Buchstaben zusammen.',
    ),
    FoundationExercise(
      id: 'vowel-length',
      topic: FoundationTopic.sounds,
      instruction: 'Lies oder höre die beiden Wörter. Vergleiche, wie lang das betonte a klingt.',
      passage: 'Rate. Ratte.',
      cards: [(text: 'Rate', picture: null), (text: 'Ratte', picture: null)],
      question: 'In welchem Wort klingt das betonte a länger?',
      options: ['In „Rate“.', 'In „Ratte“.', 'In beiden Wörtern gleich.'],
      answerIndex: 0,
      hint: 'Sprich die beiden Wörter nacheinander. Achte auf den Selbstlaut direkt nach dem Anfang.',
      explanation: 'In Rate klingt das a lang. In Ratte ist es kurz. Die beiden Wörter werden auch verschieden geschrieben.',
    ),
    FoundationExercise(
      id: 'syllables-papagei',
      topic: FoundationTopic.syllables,
      instruction: 'Sprich das Wort. Klopfe zu jedem Sprechteil und zähle mit.',
      passage: 'Papagei.',
      cards: [(text: 'Papagei', picture: null)],
      question: 'Wie viele Sprechsilben hat „Papagei“?',
      options: ['Vier.', 'Drei.', 'Zwei.'],
      answerIndex: 1,
      hint: 'Sag das Wort so, wie du es im Satz sprichst. Klopfe bei jedem neuen Sprechteil.',
      explanation: 'Papagei hat drei Sprechsilben. Du kannst nacheinander bei „Pa“, „pa“ und „gei“ klopfen.',
    ),
    FoundationExercise(
      id: 'syllables-together',
      topic: FoundationTopic.syllables,
      instruction: 'Sprich die Wörter in einem gleichmäßigen Takt. Klopfe bei jedem Sprechteil einmal.',
      passage: 'Melone. Stuhl. Laterne.',
      cards: [
        (text: 'Melone', picture: null),
        (text: 'Stuhl', picture: null),
        (text: 'Laterne', picture: null),
      ],
      question: 'Welche zwei Wörter haben gleich viele Sprechsilben?',
      options: [
        'Stuhl und Laterne.',
        'Melone und Stuhl.',
        'Melone und Laterne.',
      ],
      answerIndex: 2,
      hint:
          'Klopfe erst bei jedem Wort einzeln. Vergleiche dann deine Anzahlen.',
      explanation:
          'Melone und Laterne haben je drei Sprechsilben. Stuhl hat eine.',
    ),
    FoundationExercise(
      id: 'word-family-fahr',
      topic: FoundationTopic.wordFamilies,
      instruction: 'Achte auf den gemeinsamen Wortstamm. Ein Wort kann zum Thema Verkehr passen und doch einen anderen Stamm haben.',
      passage: 'fahren. Fahrplan. mitfahren.',
      cards: [
        (text: 'fahren', picture: null),
        (text: 'Fahrplan', picture: null),
        (text: 'mitfahren', picture: null),
      ],
      question: 'Welches Wort gehört ebenfalls zu dieser Wortfamilie?',
      options: ['Fahrgast', 'Haltestelle', 'Linienbus'],
      answerIndex: 0,
      hint: 'Lies die Wörter und suche den Teil, der in den drei Lesekarten vorkommt.',
      explanation: 'Fahrgast enthält denselben Wortstamm wie fahren, Fahrplan und mitfahren. Haltestelle und Linienbus gehören zum Verkehr, haben aber einen anderen Wortstamm.',
    ),
    FoundationExercise(
      id: 'word-family-baeckerei',
      topic: FoundationTopic.wordFamilies,
      instruction: 'Vergleiche Bedeutungen und Schreibung. Bei verwandten Wörtern kann sich ein Laut ändern.',
      passage: 'Die Bäckerei macht morgens auf. Aus dem Fenster duftet es nach frischem Brot.',
      cards: [
        (text: 'Bäckerei', picture: null),
        (text: 'Frisches Brot', picture: null),
      ],
      question: 'Welches verwandte Wort erklärt das ä in „Bäckerei“?',
      options: ['Brot', 'backen', 'basteln'],
      answerIndex: 1,
      hint: 'Suche eine Tätigkeit, die zum Wort und zur Schreibung passt.',
      explanation: 'Bäckerei gehört zu backen. Das a im verwandten Wort hilft dir, das ä zu begründen. Brot gehört zum Thema, aber zu einer anderen Wortfamilie.',
    ),
    FoundationExercise(
      id: 'listen-time',
      topic: FoundationTopic.listening,
      instruction: 'Vergleiche Zeit und Treffpunkt. Höre die ganze Ansage oder lies jede Karte.',
      passage: 'Um halb drei treffen wir uns am Eingang. Nach der Führung warten wir am Brunnen. Bringt ein leeres Heft mit.',
      cards: [
        (
          text: 'Halb drei: Treffpunkt am Eingang.',
          picture: FoundationPicture.clock,
        ),
        (
          text: 'Nach der Führung: am Brunnen warten.',
          picture: FoundationPicture.note,
        ),
        (text: 'Mitbringen: ein leeres Heft.', picture: FoundationPicture.book),
      ],
      question: 'Wo wartet die Gruppe nach der Führung?',
      options: ['Beim Eingang.', 'Im Raum mit den Heften.', 'Am Brunnen.'],
      answerIndex: 2,
      hint: 'Suche „nach der Führung“. Der erste Treffpunkt war früher.',
      explanation: 'Nach der Führung wartet die Gruppe am Brunnen. Am Eingang trifft sie sich nur zu Beginn.',
    ),
    FoundationExercise(
      id: 'listen-change',
      topic: FoundationTopic.listening,
      instruction: 'Hör oder lies, was zuerst geplant war und was sich ändert.',
      passage: 'Die Gruppe wollte am Nachmittag im Hof Rad fahren. Weil es stark regnet, geht sie stattdessen in den Turnsaal. Die Fahrräder bleiben im Schuppen.',
      cards: [
        (
          text: 'Der Plan war Rad fahren im Hof.',
          picture: FoundationPicture.bicycle,
        ),
        (text: 'Es regnet stark.', picture: FoundationPicture.umbrella),
        (
          text:
              'Die Gruppe geht in den Turnsaal. Die Räder bleiben im Schuppen.',
          picture: FoundationPicture.home,
        ),
      ],
      question: 'Was ändert die Gruppe wegen des Regens?',
      options: [
        'Sie geht in den Turnsaal.',
        'Sie fährt mit den Rädern in den Schuppen.',
        'Sie verschiebt nichts und fährt im Hof.',
      ],
      answerIndex: 0,
      hint:
          'Achte auf „stattdessen“. Danach steht, was die Gruppe jetzt macht.',
      explanation: 'Statt im Hof Rad zu fahren, geht die Gruppe in den Turnsaal. Die Fahrräder bleiben im Schuppen.',
    ),
  ];
}
