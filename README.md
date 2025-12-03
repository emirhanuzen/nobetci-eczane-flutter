# 🏥 Nöbetçi Eczane Bulucu (Duty Pharmacy Finder)

Bu proje, kullanıcıların Türkiye genelindeki nöbetçi eczanelere saniyeler içinde ulaşmasını sağlayan, **Flutter** ile geliştirilmiş cross-platform bir mobil uygulamadır.

Anlık konum verisi veya kullanıcı tarafından seçilen il/ilçe bazında dinamik sorgulama yaparak, en güncel sağlık verilerini listeler ve yol tarifi entegrasyonu sunar.

## 🚀 Öne Çıkan Özellikler

* **📍 Dinamik Konum Algılama:** Cihazın GPS sensörlerini (`Geolocator`) kullanarak kullanıcının o anki konumunu (Enlem/Boylam) tespit eder ve otomatik olarak adrese (`Geocoding`) çevirir.
* **🔄 REST API Entegrasyonu:** CollectAPI servisi ile haberleşerek (`HTTP GET`) güncel nöbetçi eczane verilerini JSON formatında çeker ve parse eder.
* **🗺️ Navigasyon Desteği:** Listelenen eczaneler için tek tıkla Google Maps üzerinden yol tarifi (`Deep Linking`) başlatır.
* **🔍 Manuel Arama:** Kullanıcılar GPS dışında, istedikleri İl ve İlçe bilgisini girerek manuel sorgulama yapabilirler.
* **Clean Architecture:** Proje, sürdürülebilirlik açısından **Model - Service - View** katmanlarına ayrılarak modüler bir yapıda kodlanmıştır.

## 🛠️ Kullanılan Teknolojiler ve Kütüphaneler

* **Framework:** Flutter & Dart
* **Networking:** `http` (API İstekleri için)
* **Location Services:** `geolocator` (GPS verisi), `geocoding` (Koordinat -> Adres dönüşümü)
* **Utilities:** `url_launcher` (Harita ve dış link yönlendirmeleri)
* **UI/UX:** Material Design 3 prensipleri, Asenkron veri akışı (`FutureBuilder`) ile kullanıcı dostu arayüz.

## 📱 Kurulum

Projeyi kendi bilgisayarınızda çalıştırmak için:

1.  Repoyu klonlayın.
2.  `flutter pub get` komutu ile paketleri yükleyin.
3.  `lib/eczane_service.dart` dosyasına kendi API anahtarınızı (CollectAPI) girin.
4.  `flutter run` ile başlatın.