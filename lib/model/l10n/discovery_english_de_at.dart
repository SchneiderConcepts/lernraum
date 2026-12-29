part of '../discovery_tasks.dart';

_Rows _english(int grade) {
  final g = grade - 1;
  return [
    for (var i = 0; i < 5; i++) _listen(g, i),
    [
      _sequence(
        'Im Klassenzimmer',
        'Ordne die Bitte mit „${_requests[g].last}“ wie im Hörtext.',
        _requests[g],
        'Die Bitte beginnt mit „${_requests[g].first}“.',
        'Höre auf das erste Wort.',
        'Welche Wörter kommen vor dem letzten Teil?',
        'Sprich die Bitte leise nach.',
        'Spiele mit jemandem die passende Antwort.',
        audio: '${_requests[g].join(' ')}${g == 3 ? '' : '.'}',
      ),
    ],
  ];
}

const _requests = [
  ['Please', 'sit', 'down'],
  ['Give me', 'the blue', 'pencil'],
  ['Please show', 'me your', 'picture'],
  ['Could you', 'help me', 'with this?'],
];

List<_Task> _listen(int g, int i) {
  final k = 5 * g + i;
  final names = [
    'Ben',
    'Lucy',
    'Tom',
    'Eva',
    'Max',
    'Lily',
    'Jack',
    'Kim',
    'Pat',
    'Sue',
    'Fred',
    'Amy',
    'Henry',
    'Nora',
    'Sam',
    'Grace',
    'Alex',
    'Molly',
    'James',
    'Rose',
  ];
  final name = names[k];
  final (word, de) = const [
    ('apple', 'Apfel'),
    ('pear', 'Birne'),
    ('banana', 'Banane'),
    ('carrot', 'Karotte'),
    ('lemon', 'Zitrone'),
    ('pencil', 'Bleistift'),
    ('ruler', 'Lineal'),
    ('book', 'Buch'),
    ('schoolbag', 'Schultasche'),
    ('rubber', 'Radiergummi'),
    ('scarf', 'Schal'),
    ('jacket', 'Jacke'),
    ('hat', 'Hut'),
    ('belt', 'Gürtel'),
    ('dress', 'Kleid'),
    ('ticket', 'Fahrkarte'),
    ('map', 'Landkarte'),
    ('suitcase', 'Koffer'),
    ('camera', 'Kamera'),
    ('passport', 'Reisepass'),
  ][k];
  final (color, shade) = const [
    ('red', 'Rot'),
    ('blue', 'Blau'),
    ('green', 'Grün'),
    ('yellow', 'Gelb'),
    ('black', 'Schwarz'),
  ][(i + g) % 5];
  final (spot, location) = const [
    ('on', 'auf'),
    ('under', 'unter'),
    ('behind', 'hinter'),
    ('next to', 'neben'),
    ('in front of', 'vor'),
  ][(i + 2 * g) % 5];
  final place = ['chair', 'table', 'bed', 'sofa'][g];
  final count = 2 + g * 4 + i;
  final amount = const [
    'zero',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
    'eleven',
    'twelve',
    'thirteen',
    'fourteen',
    'fifteen',
    'sixteen',
    'seventeen',
    'eighteen',
  ][count];
  final animals = ['dogs', 'cats', 'birds', 'rabbits', 'fish'];
  final (verb, action) = const [
    ('jump', 'Springen'),
    ('sing', 'Singen'),
    ('read', 'Lesen'),
    ('swim', 'Schwimmen'),
    ('draw', 'Zeichnen'),
    ('play football', 'Fußball spielen'),
    ('ride a horse', 'Reiten'),
    ('make a cake', 'Kuchen backen'),
    ('fly a kite', 'Drachen steigen lassen'),
    ('play chess', 'Schach spielen'),
    ('write a letter', 'Einen Brief schreiben'),
    ('feed the ducks', 'Enten füttern'),
    ('take a photo', 'Fotografieren'),
    ('wash the dishes', 'Geschirr abwaschen'),
    ('water the flowers', 'Blumen gießen'),
    ('visit a castle', 'Eine Burg besuchen'),
    ('catch a train', 'Einen Zug erwischen'),
    ('borrow a book', 'Ein Buch ausleihen'),
    ('build a bridge', 'Eine Brücke bauen'),
    ('repair a bike', 'Ein Rad reparieren'),
  ][k];
  final (weather, sky) = const [
    ('sunny', 'Sonnig'),
    ('rainy', 'Regnerisch'),
    ('windy', 'Windig'),
    ('cloudy', 'Bewölkt'),
    ('snowy', 'Es schneit'),
  ][i];
  final day = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ][(i + g) % 5];
  final scene = ['at home', 'at school', 'in the garden', 'at the station'][g];
  final line = [
    [name, 'can', verb],
    [name, 'wants to', verb],
    ['After lunch,', name, 'will $verb'],
    ['Tomorrow,', name, 'would like to $verb'],
  ][g];
  final bag = [
    ['ball', 'doll', 'train', 'boat', 'car'],
    ['pen', 'book', 'ruler', 'bag', 'pencil'],
    ['shirt', 'coat', 'dress', 'hat', 'scarf'],
    ['ticket', 'camera', 'map', 'key', 'passport'],
  ][g];
  final one = bag[i], two = bag[(i + 2) % 5], wrong = bag[(i + 3) % 5];
  final when = ['today', 'this afternoon', 'this evening', 'tomorrow'][g];
  return [
    _pick(
      'Fundstück · $name',
      'Was hat $name gefunden?',
      de,
      ['Kirsche', 'Heft', 'Hose', 'Schlüssel'][g],
      '„$word“ heißt auf Deutsch „$de“.',
      'Hör auf das Ding nach der Farbe.',
      'Was hörst du nach der Farbe?',
      'Male den Fund.',
      'Sprich das Wort nach.',
      audio: g == 0 ? 'A $color $word.' : '$name found a $color $word $scene.',
    ),
    _pick(
      'Farben · $name',
      'Welche Farbe hat der Ball von $name?',
      shade,
      shade == 'Blau' ? 'Rot' : 'Blau',
      '„$color“ bedeutet $shade.',
      'Achte auf das Wort bei ball.',
      'Hör dir die Farbangabe noch einmal an.',
      'Finde etwas in dieser Farbe.',
      'Nenne die Farbe auf Englisch.',
      audio: [
        '$name has a $color ball.',
        'The ball in front of $name is $color.',
        'The box is white, but the ball for $name is $color.',
        '$name wanted a pink ball but got a $color one instead.',
      ][g],
    ),
    _pick(
      'Tiere · $name',
      'Wie viele Tiere sieht $name?',
      '$count',
      '${count + 1}',
      '„$amount“ ist die Zahl $count.',
      'Höre auf das Zahlwort.',
      'Es steht direkt vor der Tierart.',
      'Zeichne für jedes Tier einen Punkt.',
      'Zähle die Punkte auf Englisch.',
      audio: g == 0
          ? '$amount ${animals[i]}.'
          : '$name can see $amount ${animals[i]} $scene.',
    ),
    _pick(
      'Suchspiel · $name',
      'Wo ist der Teddy von $name? Welches Wort passt?',
      location,
      location == 'unter' ? 'auf' : 'unter',
      '„$spot“ beschreibt die Lage und bedeutet hier „$location“.',
      'Höre auf den Ort.',
      'Suche die Wörter vor „the $place“.',
      'Zeige die Lage mit zwei Dingen.',
      'Sage den Satz mit einem anderen Ort.',
      audio: g == 0
          ? '$spot the $place.'
          : '$name left the teddy $spot the $place.',
    ),
    _pick(
      'Freizeit · $name',
      'Was möchte $name tun?',
      action,
      ['Tanzen', 'Laufen', 'Singen', 'Kochen'][g],
      '„$verb“ bedeutet hier „$action“.',
      'Stell dir eine Bewegung vor.',
      'Achte auf den letzten Satzteil.',
      'Stelle die Tätigkeit ohne Worte dar.',
      'Sage dazu den englischen Ausdruck.',
      audio: g == 0 ? 'I want to $verb.' : '$name would like to $verb $when.',
    ),
    _pick(
      'Wetter · $name',
      'Wie ist das Wetter bei $name am ${['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag'][(i + g) % 5]}?',
      sky,
      sky == 'Sonnig' ? 'Windig' : 'Sonnig',
      '„$weather“ beschreibt das Wetter. Hier passt „$sky“.',
      'Achte auf den Wetterbericht.',
      'Welches Wort beschreibt den Himmel?',
      'Zeichne das Wettersymbol.',
      'Erfinde einen Wetterbericht für den nächsten Tag.',
      audio: [
        '$day is $weather.',
        '$name says it will be $weather on $day morning.',
        'On $day it will be $weather where $name lives.',
        'On Sunday it will be foggy, but on $day it will be $weather.',
      ][g],
    ),
    _both(
      'Einpacken · $name',
      'Welche zwei Dinge nimmt $name mit?',
      one,
      two,
      wrong,
      'Im Hörtext gehören „$one“ und „$two“ ins Gepäck.',
      'Höre auf zwei Dinge.',
      'Ein Ding steht nach „and“.',
      'Zeichne beide Dinge.',
      'Sprich beide Wörter nach.',
      audio: '$name needs a $one and a $two $when.',
    ),
    _sequence(
      'Satzbau · $name',
      'Hör zu. Lege den Satz über $name in die richtige Reihenfolge.',
      line,
      'Am Anfang hörst du „${line.first}“. Danach folgt „${line[1]}“.',
      'Hör auf den Beginn.',
      'Welche Wörter gehören zum Ende?',
      'Sprich den ganzen Satz.',
      'Ersetze den Namen durch einen anderen.',
      audio: '${line.join(' ')}.',
    ),
  ];
}
