class Institution {
  final String id;
  final String nom;
  final String codeAuth;

  Institution({
    required this.id,
    required this.nom,
    required this.codeAuth,
  });

  Map<String, dynamic> toMap() => {
    'id_institution': id,
    'nom': nom,
    'code_authentification': codeAuth,
  };
}
