const collections = {
  nature: ['Im Naturpark', 'Samen', 'Samen'],
  space: ['Auf der Raumstation', 'Messwert', 'Messwerte'],
  art: ['Im Malatelier', 'Mosaikstein', 'Mosaiksteine'],
  fantasy: ['Im Zauberturm', 'Glasperle', 'Glasperlen'],
  music: ['Im Proberaum', 'Notenblatt', 'Notenblätter'],
  unicorns: ['Auf der Einhornwiese', 'Zauberstein', 'Zaubersteine'],
  dinosaurs: ['Im Dinotal', 'Dino-Ei', 'Dino-Eier'],
  baking: ['In der Backstube', 'Keks', 'Kekse'],
  fashion: ['In der Schneiderei', 'Knopf', 'Knöpfe'],
  horses: ['Im Reitstall', 'Hufeisen', 'Hufeisen'],
  pets: ['Im Tierheim', 'Leckerli', 'Leckerlis'],
  vehicles: ['Im Techniklager', 'Bauteil', 'Bauteile'],
};

export function themedArithmetic(interest, {a, b, op}) {
  const collection = collections[interest];
  if (!collection) throw new Error(`Missing themed collection for ${interest}`);
  const [place, singular, plural] = collection;
  const amount = number => `${number} ${number === 1 ? singular : plural}`;
  const packages = number => `${number} ${number === 1 ? 'Paket' : 'Pakete'}`;
  switch (op) {
    case '+': return `${place} ${a === 1 ? 'liegt' : 'liegen'} ${amount(a)} bereit. ${b} ${b === 1 ? 'kommt' : 'kommen'} dazu. Wie viele sind es zusammen?`;
    case '−': return `${place} ${a === 1 ? 'liegt' : 'liegen'} ${amount(a)} bereit. ${b} ${b === 1 ? 'wird' : 'werden'} weggenommen. Wie viele bleiben übrig?`;
    case '×': return `${place} gibt es ${a} ${a === 1 ? 'Paket' : 'gleich große Pakete'} mit je ${amount(b)}. Wie viele sind es zusammen?`;
    case '÷': return `${place} ${a === 1 ? 'wird' : 'werden'} ${amount(a)} gleichmäßig auf ${packages(b)} verteilt. Wie viele kommen in jedes Paket?`;
    default: throw new Error(`Unsupported operation ${op}`);
  }
}
