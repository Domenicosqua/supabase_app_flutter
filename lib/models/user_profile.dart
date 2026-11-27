class UserProfile {
  final String id;
  final String username;
  final String? avatarUrl;
  final DateTime birthdate;

  UserProfile({
    required this.id,
    required this.username,
    required this.birthdate,
    this.avatarUrl,
  });

  // questo metodo getter ci permette di calcolare l'età dell'utente
  // in base alla data di nascita e la data di oggi calcola prima la differenza e poi verifica se il compleanno
  // dell'anno corrente è già passato o meno così da sapere se ha un anno in più o meno.
  int get age {
    final today = DateTime.now();
    int age = today.year - birthdate.year;
    // questo if ci permette di verificare se il compleanno è già passato
    if (today.month < birthdate.month ||
        (today.month == birthdate.month && today.day < birthdate.day)) {
      age--;
    }
    return age;
  }

  // adesso creiamo il metodo per trasformare un json in map di ritorno dal db
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'],
      username: map['username'],
      birthdate: DateTime.parse(map['birthdate']),
      avatarUrl: map['avatar_url'],
    );
  }

  // metodo per salvare e aggiornare i dati su db, converte l'oggetto da map a json
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'birthdate': birthdate.toIso8601String(),
      'avatar_url': avatarUrl,
    };
  }
}
