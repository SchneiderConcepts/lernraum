import { readingTasks } from './reading.js';

export const content = {
  brand: 'Lernraum', storageKey: 'learning-prototype-v1', grades: [1, 2],
  roundSize: 5,
  readingRoundSize: 3,
  readingTasks,
  interests: [
    { id: 'nature', label: 'Tiere & Natur', icon: '✿', stories: [
      { start: 'Im Garten sind {a} Schmetterlinge.', add: '{b} fliegen dazu.', subtract: '{b} fliegen weg.' },
      { start: 'Am Teich sitzen {a} Frösche.', add: '{b} hüpfen dazu.', subtract: '{b} hüpfen weg.' }
    ] },
    { id: 'space', label: 'Weltraum', icon: '✦', stories: [
      { start: 'Auf dem Mond stehen {a} Roboter.', add: '{b} kommen dazu.', subtract: '{b} fahren weg.' },
      { start: 'Auf der Raumstation liegen {a} Mondsteine in einer Kiste.', add: 'Du legst {b} dazu.', subtract: 'Du nimmst {b} heraus.' }
    ] },
    { id: 'art', label: 'Kunst & Farben', icon: '◈', stories: [
      { start: 'Auf einem Bild kleben {a} Sterne.', add: 'Du klebst {b} dazu.', subtract: 'Du löst {b} ab.' },
      { start: 'Auf dem Maltisch liegen {a} Buntstifte.', add: 'Du legst {b} dazu.', subtract: 'Du räumst {b} weg.' }
    ] },
    { id: 'fantasy', label: 'Magie & Fantasie', icon: '☾', stories: [
      { start: 'In der Schatzkiste liegen {a} Glitzersteine.', add: 'Der Drache legt {b} dazu.', subtract: 'Der Drache nimmt {b} heraus.' },
      { start: 'Im Hexenhaus stehen {a} Zaubertränke im Regal.', add: 'Die Hexe stellt {b} dazu.', subtract: 'Die Hexe nimmt {b} aus dem Regal.' }
    ] },
    { id: 'music', label: 'Musik & Tanz', icon: '♫', stories: [
      { start: 'In der Musikkiste liegen {a} Rasseln.', add: 'Du legst {b} dazu.', subtract: 'Du nimmst {b} heraus.' },
      { start: 'Auf dem Tanzplatz tanzen {a} Kinder.', add: '{b} kommen dazu.', subtract: '{b} gehen vom Platz.' }
    ] },
    { id: 'vehicles', label: 'Fahrzeuge & Technik', icon: '⚙', stories: [
      { start: 'Auf einem Parkplatz stehen {a} Autos.', add: '{b} fahren dazu.', subtract: '{b} fahren weg.' },
      { start: 'In der Werkstatt liegen {a} Räder.', add: 'Du legst {b} dazu.', subtract: 'Du räumst {b} weg.' }
    ] }
  ],
  tasks: {
    1: [
      { id: 'g1-01', a: 4, op: '+', instruction: 'Zähle zusammen.', b: 3, hint: 'Beginne bei 4 und zähle 3 weiter.' },
      { id: 'g1-02', a: 9, op: '−', instruction: 'Nimm weg.', b: 4, hint: 'Beginne bei 9 und zähle 4 zurück.' },
      { id: 'g1-03', a: 6, op: '+', instruction: 'Zähle zusammen.', b: 4, hint: 'Beginne bei 6 und zähle 4 weiter.' },
      { id: 'g1-04', a: 12, op: '−', instruction: 'Nimm weg.', b: 2, hint: 'Beginne bei 12 und zähle 2 zurück.' },
      { id: 'g1-05', a: 8, op: '+', instruction: 'Zähle zusammen.', b: 5, hint: 'Beginne bei 8 und zähle zuerst bis 10.' },

      { id: 'g1-06', a: 2, op: '+', instruction: 'Zähle zusammen.', b: 5, hint: 'Beginne bei 2 und zähle 5 weiter.' },
      { id: 'g1-07', a: 8, op: '−', instruction: 'Nimm weg.', b: 3, hint: 'Beginne bei 8 und zähle 3 zurück.' },
      { id: 'g1-08', a: 5, op: '+', instruction: 'Zähle zusammen.', b: 4, hint: 'Beginne bei 5 und zähle 4 weiter.' },
      { id: 'g1-09', a: 10, op: '−', instruction: 'Nimm weg.', b: 6, hint: 'Stell dir 10 Punkte vor und streiche 6 weg.' },
      { id: 'g1-10', a: 3, op: '+', instruction: 'Zähle zusammen.', b: 6, hint: 'Beginne bei 6 und zähle 3 weiter.' },

      { id: 'g1-11', a: 10, op: '+', instruction: 'Zähle zusammen.', b: 4, hint: 'Beginne bei 10 und zähle 4 weiter.' },
      { id: 'g1-12', a: 16, op: '−', instruction: 'Nimm weg.', b: 6, hint: 'Stell dir 16 Punkte vor und streiche 6 weg.' },
      { id: 'g1-13', a: 11, op: '+', instruction: 'Zähle zusammen.', b: 5, hint: 'Beginne bei 11 und zähle 5 weiter.' },
      { id: 'g1-14', a: 18, op: '−', instruction: 'Nimm weg.', b: 3, hint: 'Beginne bei 18 und zähle 3 zurück.' },
      { id: 'g1-15', a: 15, op: '+', instruction: 'Zähle zusammen.', b: 2, hint: 'Beginne bei 15 und zähle 2 weiter.' },

      { id: 'g1-16', a: 7, op: '+', instruction: 'Zähle zusammen.', b: 5, hint: 'Beginne bei 7 und zähle zuerst bis 10.' },
      { id: 'g1-17', a: 9, op: '+', instruction: 'Zähle zusammen.', b: 4, hint: 'Beginne bei 9. Zähle zuerst nur eins weiter.' },
      { id: 'g1-18', a: 13, op: '−', instruction: 'Nimm weg.', b: 5, hint: 'Beginne bei 13 und zähle zuerst bis 10 zurück.' },
      { id: 'g1-19', a: 8, op: '+', instruction: 'Zähle zusammen.', b: 7, hint: 'Beginne bei 8. Zähle zuerst nur zwei weiter.' },
      { id: 'g1-20', a: 17, op: '−', instruction: 'Nimm weg.', b: 8, hint: 'Beginne bei 17 und zähle zuerst bis 10 zurück.' }
    ],
    2: [
      { id: 'g2-01', a: 20, op: '+', instruction: 'Zähle zusammen.', b: 30, hint: 'Zähle die Zehner zusammen.' },
      { id: 'g2-02', a: 70, op: '−', instruction: 'Nimm weg.', b: 20, hint: 'Nimm 2 Zehner von den 7 Zehnern weg.' },
      { id: 'g2-03', a: 34, op: '+', instruction: 'Zähle zusammen.', b: 5, hint: 'Zähle zuerst die Einer zusammen.' },
      { id: 'g2-04', a: 58, op: '−', instruction: 'Nimm weg.', b: 6, hint: 'Nimm zuerst 6 Einer weg.' },
      { id: 'g2-05', a: 42, op: '+', instruction: 'Zähle zusammen.', b: 23, hint: 'Zähle zuerst die Zehner zusammen.' },

      { id: 'g2-06', a: 30, op: '+', instruction: 'Zähle zusammen.', b: 40, hint: 'Zähle die Zehnerstreifen aus beiden Gruppen.' },
      { id: 'g2-07', a: 90, op: '−', instruction: 'Nimm weg.', b: 50, hint: 'Lass die 5 durchgestrichenen Zehnerstreifen weg.' },
      { id: 'g2-08', a: 26, op: '+', instruction: 'Zähle zusammen.', b: 3, hint: 'Zähle zuerst die einzelnen Kästchen zusammen.' },
      { id: 'g2-09', a: 47, op: '−', instruction: 'Nimm weg.', b: 5, hint: 'Lass die 5 durchgestrichenen Einer weg.' },
      { id: 'g2-10', a: 35, op: '+', instruction: 'Zähle zusammen.', b: 20, hint: 'Zähle zuerst die Zehner aus beiden Gruppen.' },

      { id: 'g2-11', a: 23, op: '+', instruction: 'Zähle zusammen.', b: 14, hint: 'Zähle zuerst alle Zehnerstreifen.' },
      { id: 'g2-12', a: 68, op: '−', instruction: 'Nimm weg.', b: 24, hint: 'Lass zuerst die 2 durchgestrichenen Zehnerstreifen weg.' },
      { id: 'g2-13', a: 51, op: '+', instruction: 'Zähle zusammen.', b: 27, hint: 'Zähle zuerst die einzelnen Kästchen zusammen.' },
      { id: 'g2-14', a: 96, op: '−', instruction: 'Nimm weg.', b: 35, hint: 'Lass zuerst die 5 durchgestrichenen Einer weg.' },
      { id: 'g2-15', a: 43, op: '+', instruction: 'Zähle zusammen.', b: 32, hint: 'Zähle zuerst die Zehner aus beiden Gruppen.' },

      { id: 'g2-16', a: 27, op: '+', instruction: 'Zähle zusammen.', b: 8, hint: 'Beginne bei 27. Zähle zuerst nur 3 Einer dazu.' },
      { id: 'g2-17', a: 85, op: '−', instruction: 'Nimm weg.', b: 23, hint: 'Lass zuerst die 2 durchgestrichenen Zehnerstreifen weg.' },
      { id: 'g2-18', a: 36, op: '+', instruction: 'Zähle zusammen.', b: 17, hint: 'Zähle bei den Einern zuerst 4 zur 6 dazu.' },
      { id: 'g2-19', a: 97, op: '−', instruction: 'Nimm weg.', b: 46, hint: 'Lass zuerst die 6 durchgestrichenen Einer weg.' },
      { id: 'g2-20', a: 60, op: '+', instruction: 'Zähle zusammen.', b: 40, hint: 'Zähle von 60 in Zehnerschritten weiter.' }
    ]
  }
};
