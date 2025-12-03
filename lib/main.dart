import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // YENİ: GPS için
import 'package:geocoding/geocoding.dart'; // YENİ: Adres çevirmek için
import 'package:url_launcher/url_launcher.dart';
import 'eczane_model.dart';
import 'eczane_service.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.red, useMaterial3: true),
      home: EczaneSayfasi(),
    ),
  );
}

class EczaneSayfasi extends StatefulWidget {
  @override
  _EczaneSayfasiState createState() => _EczaneSayfasiState();
}

class _EczaneSayfasiState extends State<EczaneSayfasi> {
  final EczaneService _service = EczaneService();

  // Varsayılan değerler (GPS çalışmazsa burası görünür)
  String secilenIl = "Elazig";
  String secilenIlce = "Merkez";

  late Future<List<Eczane>> _eczaneListesi;
  bool konumYukleniyor = false; // Yükleniyor animasyonu için

  @override
  void initState() {
    super.initState();
    // Uygulama açılır açılmaz konumu bulmaya çalışsın mı?
    // İstersen direkt GPS'i başlatabiliriz:
    konumuBulVeGetir();
  }

  void verileriGetir() {
    setState(() {
      _eczaneListesi = _service.eczaneleriGetir(secilenIl, secilenIlce);
    });
  }

  // YENİ: Türkçe karakterleri İngilizceye çeviren yardımcı fonksiyon
  // API "Elazığ" kelimesini bazen anlamayabilir, "Elazig" yapmak garantidir.
  String karakterleriDuzelt(String metin) {
    var trMap = {
      'ı': 'i',
      'İ': 'i',
      'ş': 's',
      'Ş': 's',
      'ğ': 'g',
      'Ğ': 'g',
      'ü': 'u',
      'Ü': 'u',
      'ö': 'o',
      'Ö': 'o',
      'ç': 'c',
      'Ç': 'c',
    };
    String sonuc = metin;
    trMap.forEach((tr, eng) {
      sonuc = sonuc.replaceAll(tr, eng);
    });
    return sonuc;
  }

  // YENİ: Mühendislik Harikası GPS Fonksiyonumuz
  Future<void> konumuBulVeGetir() async {
    setState(() {
      konumYukleniyor = true;
    }); // Loading başlat

    try {
      // 1. İzin Kontrolü
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception("Konum izni verilmedi");
        }
      }

      // 2. Koordinatları Al
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 3. Koordinatı Adrese Çevir (Geocoding)
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark yer = placemarks.first;

        // Gelen veriyi temizle (AdministrativeArea = İl, SubAdministrativeArea = İlçe)
        String gpsIl = karakterleriDuzelt(yer.administrativeArea ?? "Elazig");
        String gpsIlce = karakterleriDuzelt(
          yer.subAdministrativeArea ?? "Merkez",
        );

        // Bazen şehir isimleri "Elazığ İli" diye gelir, "İli" kelimesini silelim
        gpsIl = gpsIl.replaceAll(" Ili", "").replaceAll(" ili", "").trim();

        setState(() {
          secilenIl = gpsIl;
          secilenIlce = gpsIlce;
          konumYukleniyor = false;
        });

        // 4. API'den Veriyi Çek
        verileriGetir();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Konum bulundu: $secilenIl / $secilenIlce")),
        );
      }
    } catch (e) {
      setState(() {
        konumYukleniyor = false;
      });
      print("GPS Hatası: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Konum bulunamadı, varsayılan gösteriliyor.")),
      );
      verileriGetir(); // Hata olsa bile varsayılanı getir
    }
  }

  Future<void> _haritadaAc(String loc, String eczaneIsmi) async {
    if (loc.isEmpty) return;
    final Uri googleMapsUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$loc",
    );
    try {
      if (!await launchUrl(
        googleMapsUrl,
        mode: LaunchMode.externalApplication,
      )) {
        throw Exception('Harita açılamadı');
      }
    } catch (e) {
      print("Harita hatası: $e");
    }
  }

  void konumDegistirPenceresi() {
    TextEditingController ilController = TextEditingController(text: secilenIl);
    TextEditingController ilceController = TextEditingController(
      text: secilenIlce,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Konum Değiştir"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ilController,
                decoration: InputDecoration(labelText: "Şehir"),
              ),
              TextField(
                controller: ilceController,
                decoration: InputDecoration(labelText: "İlçe"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  secilenIl = karakterleriDuzelt(ilController.text);
                  secilenIlce = karakterleriDuzelt(ilceController.text);
                });
                Navigator.pop(context);
                verileriGetir();
              },
              child: Text("Getir"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Nöbetçi Eczaneler",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            Text(
              konumYukleniyor
                  ? "Konum bulunuyor..."
                  : "$secilenIl / $secilenIlce",
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        backgroundColor: Colors.redAccent,
        actions: [
          // YENİ: GPS Butonu
          IconButton(
            icon: Icon(Icons.my_location, color: Colors.white),
            onPressed: konumuBulVeGetir,
            tooltip: "Konumumu Bul",
          ),
          IconButton(
            icon: Icon(Icons.edit_location_alt, color: Colors.white),
            onPressed: konumDegistirPenceresi,
            tooltip: "Elle Seç",
          ),
        ],
      ),
      body: konumYukleniyor
          ? Center(child: CircularProgressIndicator(color: Colors.red))
          : FutureBuilder<List<Eczane>>(
              future: _eczaneListesi,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Hata: ${snapshot.error}"));
                } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  var eczaneler = snapshot.data!;
                  return ListView.builder(
                    itemCount: eczaneler.length,
                    itemBuilder: (context, index) {
                      var eczane = eczaneler[index];
                      return Card(
                        margin: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        elevation: 3,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.red[100],
                            child: Icon(
                              Icons.local_pharmacy,
                              color: Colors.red,
                            ),
                          ),
                          title: Text(
                            eczane.isim,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(eczane.ilce),
                              Text(
                                eczane.adres,
                                style: TextStyle(fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                          trailing: InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "${eczane.isim} için yol tarifi...",
                                  ),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              _haritadaAc(eczane.loc, eczane.isim);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.blue.shade200),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Götür",
                                    style: TextStyle(
                                      color: Colors.blue,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Icon(
                                    Icons.directions,
                                    color: Colors.blue,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                } else {
                  return Center(child: Text("Eczane bulunamadı."));
                }
              },
            ),
    );
  }
}
