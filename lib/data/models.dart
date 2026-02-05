import 'dart:convert';

class EcoUser {
  final String name;
  final String email;
  int points;

  EcoUser({required this.name, required this.email, this.points = 0});
}

class EcoBin {
  final String id;
  final String title;
  final double lat;
  final double lng;
  final String qrPayload;
  final DateTime createdAt;

  const EcoBin({required this.id, required this.title, required this.lat, required this.lng, required this.qrPayload, required this.createdAt});

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'lat': lat,
    'lng': lng,
    'qrPayload': qrPayload,
    'createdAt': createdAt.toIso8601String(),
  };

  static EcoBin fromJson(Map<String, dynamic> json) => EcoBin(
    id: (json['id'] ?? '').toString(),
    title: (json['title'] ?? '').toString(),
    lat: (json['lat'] as num?)?.toDouble() ?? 0,
    lng: (json['lng'] as num?)?.toDouble() ?? 0,
    qrPayload: (json['qrPayload'] ?? '').toString(),
    createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.fromMillisecondsSinceEpoch(0),
  );

  static String encodeList(List<EcoBin> bins) => jsonEncode(bins.map((b) => b.toJson()).toList());

  static List<EcoBin> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.map((e) {
        if (e is Map) {
          return EcoBin.fromJson(e.map((k, v) => MapEntry(k.toString(), v)));
        }
        return null;
      }).whereType<EcoBin>().toList();
    } catch (_) {
      return [];
    }
  }
}

class EcoTransaction {
  final String id;
  final String title;
  final int points;
  final DateTime date;
  final bool isExpense; // true if spent, false if earned
  final String? binId;
  final int? bottles;
  final String? photoPath;

  EcoTransaction({
    required this.id,
    required this.title,
    required this.points,
    required this.date,
    required this.isExpense,
    this.binId,
    this.bottles,
    this.photoPath,
  });
}

class EcoProduct {
  final String id;
  final String title;
  final String imagePath;
  final int pricePoints;
  final String description;

  const EcoProduct({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.pricePoints,
    required this.description,
  });
}

// Mock Data
final List<EcoProduct> mockProducts = [
  const EcoProduct(
    id: '1',
    title: 'Скидка на кофе',
    imagePath: 'assets/images/coffee_cup_brown_1770107927081.jpg',
    pricePoints: 100,
    description: 'Получите скидку 20% в нашей партнерской кофейне.',
  ),
  const EcoProduct(
    id: '2',
    title: 'Эко-бутылка',
    imagePath: 'assets/images/reusable_eco_water_bottle_green_1770107927925.jpg',
    pricePoints: 500,
    description: 'Стильная многоразовая бутылка для воды.',
  ),
  const EcoProduct(
    id: '3',
    title: 'Сертификат',
    imagePath: 'assets/images/gift_certificate_card_white_1770107928707.png',
    pricePoints: 1000,
    description: 'Подарочный сертификат на 500₽ в эко-магазин.',
  ),
];
