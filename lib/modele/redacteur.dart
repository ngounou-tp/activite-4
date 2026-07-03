class Redacteur {
  final int? id;
  final String nom;
  final String prenom;
  final String email;

  Redacteur({this.id, required this.nom, required this.prenom, required this.email});

  Redacteur.withoutId({required this.nom, required this.prenom, required this.email}) : id = null;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
  }

  factory Redacteur.fromMap(Map<String, dynamic> map) {
    return Redacteur(
      id: map['id'] is int ? map['id'] as int : map['id'] != null ? int.tryParse(map['id'].toString()) : null,
      nom: map['nom'] as String,
      prenom: map['prenom'] as String,
      email: map['email'] as String,
    );
  }
}
