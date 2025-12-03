import 'dart:convert';
import 'package:http/http.dart' as http;
import 'eczane_model.dart';

class EczaneService {
  // BURAYA DİKKAT: CollectAPI'den aldığın kodu tırnak içine yapıştır.
  // Örnek: "apikey 234sdf78s7d8f:3423sdfdsf34"
  final String _apiKey = "apikey 4q2ExsK1gv8SixSvK9HpLQ:2mAkv8Db9udTqpXKX0TSoV";
  final String _baseUrl = "https://api.collectapi.com/health/dutyPharmacy";

  Future<List<Eczane>> eczaneleriGetir(String il, String ilce) async {
    // Türkçe karakter sorunu olmaması için parametreleri İngilizce karakterle girmek gerekebilir
    var url = Uri.parse("$_baseUrl?il=$il&ilce=$ilce");

    var response = await http.get(
      url,
      headers: {'authorization': _apiKey, 'content-type': 'application/json'},
    );

    if (response.statusCode == 200) {
      var jsonBody = json.decode(response.body);

      if (jsonBody['success'] == true) {
        List<dynamic> data = jsonBody['result'];
        return data.map((json) => Eczane.fromJson(json)).toList();
      } else {
        return []; // Başarısız ise boş liste dön
      }
    } else {
      throw Exception("API Hatası: ${response.statusCode}");
    }
  }
}
