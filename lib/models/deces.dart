class Deces {
  final String id;
  final String idNaissance;
  final DateTime dateDeces;
  final String lieu;
  final String cause;

  Deces({
    required this.id,
    required this.idNaissance,
    required this.dateDeces,
    required this.lieu,
    required this.cause,
  });

  Map<String, dynamic> toMap() => {
    'id_deces': id,
    'id_naissance': idNaissance,
    'date_deces': dateDeces.toIso8601String(),
    'lieu_deces': lieu,
    'cause': cause,
  };
}
