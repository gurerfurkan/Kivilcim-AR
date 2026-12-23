# Kıvılcım AR

Kıvılcım Studio · Mobil Uygulama Geliştirme · Aşama 1

İki telefonun aynı özel odada sanal etiketleme maçı yapması için geliştirilen Flutter projesi.

## İş bölümü

- Furkan Gürer (@gurerfurkan) — E3 oyun ekranı, kamera, jiroskop, maç modelleri ve oda iletişimi.
- Nisa Nur Akbıyık (@akbiyiknisa) — ana menü, lobi, ayarlar, sonuç, geçmiş, ortak bileşenler, form ve yerel kayıt.
- Ortak — ekran entegrasyonu, testler ve dokümantasyon.

Ana menüden Alıştırma, Oda kur, Odaya katıl, Maç geçmişi veya Ayarlar seçilir. Oda anahtarını yalnızca diğer oyuncuyla paylaşın. Bağlantı Oyuna geç ile başlar. Takma ad yerel olarak gösterilir. Sonucu göster ile skor ve oyun ekranında geçirilen süre son 50 kayda eklenir. Geçmişten ayrıntılar açılır. Ayarlar ve geçmiş shared_preferences ile saklanır. Kamera ve jiroskop isteğe bağlıdır. Ekrandaki daireyi merkeze sürükleyip Etiketle düğmesine basın. Her isabet 25 can azaltır. Dört isabet bir raunt, üç raunt bir maç kazandırır. Kamera görüntüsü cihazda kalır. Flutter sürümünde hedef sanal dairedir. Gerçek vücut algılama bu modüle dahil değildir.

## Kurulum

Flutter 3.29.3 ve Dart 3.7.2 ile hazırlanmıştır. Android SDK veya iOS için macOS ve Xcode gerekir.

```sh
dart tool/setup.dart
flutter pub get
flutter analyze
flutter test
flutter run
```

İlk komut, eksik Android ve iOS şablonlarını üretip kamera ve hareket izinlerini ekler. Mevcut platform klasörlerine dokunmaz.

Varsayılan alıştırma ağ bağlantısı gerektirmez. İki cihazda aynı yeni 32 karakterlik küçük harfli onaltılık anahtarı kullanarak çevrimiçi deneme için `flutter run --dart-define=ROOM_KEY=...` çalıştırın. Üç noktanın yerine oda anahtarınızı yazın. Anahtarı Git'e eklemeyin. İki cihazda Hazırım'a dokunun. Sunucuya HTTPS POST /game üzerinden yalnızca oda anahtarı, geçici oyuncu kimliği, eylem ve isabet bilgisi gider. Sunucu mermi, can ve skoru günceller. İlk sürümde isabeti istemci bildirir.

## Entegrasyon

Lobi RoomService.newId() ile anahtar üretir. İki kullanıcı aynı oda anahtarını kullanır. GameScreen(room: RoomService(key), onFinished: ...) maç sonunda MatchResult döndürür. Sonuç ekranına geçişi çağıran ekran yönetir. Model ve servisler lib/models, lib/providers ve lib/services altındadır.

## Kaynaklar

Flutter proje şablonu ve Material bileşenleri (https://docs.flutter.dev/), https://pub.dev/packages/camera, https://pub.dev/packages/sensors_plus, https://pub.dev/packages/http. OpenAI ChatGPT, oyun modülünün kodunun, testlerin ve dokümantasyonun hazırlanmasında kullanıldı.

Arayüz, yerel kayıt ve entegrasyon kodunda OpenAI ChatGPT desteği kullanıldı. Veri denetimi için `dart --enable-asserts test/profile_check.dart` çalıştırın.
