enum CompanionAnimal { fox, owl, rabbit, turtle }

enum CompanionName {
  schnips,
  knopf,
  krumsel,
  wusel,
  floeckchen,
  purzel,
  pupsgesicht,
  kicherknopf,
}

final class CompanionIdentity {
  const CompanionIdentity(this.animal, this.name);

  final CompanionAnimal animal;
  final CompanionName name;

  static CompanionIdentity? fromMap(Map<String, dynamic>? map) {
    final animal = CompanionAnimal.values
        .where((animal) => animal.name == map?['animal'])
        .firstOrNull;
    final name = CompanionName.values
        .where((name) => name.name == map?['name'])
        .firstOrNull;
    if (animal == null || name == null) return null;
    return CompanionIdentity(animal, name);
  }

  Map<String, String> toMap() => {'animal': animal.name, 'name': name.name};
}
