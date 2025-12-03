class Eczane {
  final String isim;
  final String adres;
  final String telefon;
  final String ilce;
  final String loc; // YENİ: Koordinat bilgisi (Örn: "39.92,32.85")

  Eczane({
    required this.isim,
    required this.adres,
    required this.telefon,
    required this.ilce,
    required this.loc, // YENİ
  });

  factory Eczane.fromJson(Map<String, dynamic> json) {
    return Eczane(
      isim: json['name'] ?? 'Bilinmiyor',
      adres: json['address'] ?? 'Adres yok',
      telefon: json['phone'] ?? '',
      ilce: json['dist'] ?? '',
      loc: json['loc'] ?? '', // YENİ: JSON'dan 'loc' verisini çekiyoruz
    );
  }
}
