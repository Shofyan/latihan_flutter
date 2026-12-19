class AppUser {
  const AppUser({
    required this.id,
    required this.nama,
    required this.email,
    this.umur,
    this.saldo = 0,
  });

  final int id;
  final String nama;
  final String email;
  final int? umur;
  final double saldo;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: (json['id'] as num).toInt(),
    nama: json['nama'] as String,
    email: json['email'] as String,
    umur: (json['umur'] as num?)?.toInt(),
    saldo: (json['saldo'] as num).toDouble(),
  );

  Map<String, dynamic> toJson({bool includeId = true}) => {
    if (includeId) 'id': id,
    'nama': nama.trim(),
    'email': email.trim().toLowerCase(),
    'umur': umur,
    'saldo': saldo,
  };
}
