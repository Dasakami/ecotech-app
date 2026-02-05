import 'package:flutter/material.dart';
import 'models.dart';

// Mock storage since SharedPreferences is having resolution issues in the environment
class MockStorage {
  static final Map<String, dynamic> _storage = {};

  static Future<void> setString(String key, String value) async {
    _storage[key] = value;
  }

  static Future<String?> getString(String key) async {
    return _storage[key];
  }

  static Future<void> setInt(String key, int value) async {
    _storage[key] = value;
  }

  static Future<int?> getInt(String key) async {
    return _storage[key];
  }

  static Future<void> clear() async {
    _storage.clear();
  }
  
  static bool containsKey(String key) {
      return _storage.containsKey(key);
  }
}

class AppState extends ChangeNotifier {
  EcoUser? _currentUser;
  final List<EcoTransaction> _transactions = [];
  List<EcoBin> _bins = const [];
  bool _isAdmin = false;
  bool _isLoading = false;

  EcoUser? get currentUser => _currentUser;
  List<EcoTransaction> get transactions => List.unmodifiable(_transactions);
  List<EcoBin> get bins => List.unmodifiable(_bins);
  bool get isAdmin => _isAdmin;
  bool get isLoading => _isLoading;

  AppState() {
    _loadState();
  }

  Future<void> _loadState() async {
    final points = await MockStorage.getInt('points') ?? 0;
    final name = await MockStorage.getString('name') ?? 'User';
    final email = await MockStorage.getString('email') ?? 'user@example.com';
    final rawBins = await MockStorage.getString('bins');
    final isAdminRaw = await MockStorage.getString('is_admin');
    
    // Check if we have a "session"
    if (MockStorage.containsKey('name')) {
        _currentUser = EcoUser(name: name, email: email, points: points);
    }

    _isAdmin = isAdminRaw == '1';
    final loadedBins = rawBins == null ? <EcoBin>[] : EcoBin.decodeList(rawBins);
    if (loadedBins.isEmpty) {
      _bins = [
        EcoBin(
          id: 'bin_demo_1',
          title: 'Бак у входа в парк',
          lat: 43.2389,
          lng: 76.8897,
          qrPayload: 'ECOTECH:BIN:bin_demo_1',
          createdAt: DateTime.now(),
        ),
        EcoBin(
          id: 'bin_demo_2',
          title: 'Контейнер возле ТРЦ',
          lat: 43.2500,
          lng: 76.9100,
          qrPayload: 'ECOTECH:BIN:bin_demo_2',
          createdAt: DateTime.now(),
        ),
      ];
      await MockStorage.setString('bins', EcoBin.encodeList(_bins));
    } else {
      _bins = loadedBins;
    }

    notifyListeners();
  }

  Future<bool> adminLogin({required String login, required String password}) async {
    // Local-only demo auth.
    if (login == 'Admin' && password == 'h72ivh-19') {
      _isAdmin = true;
      await MockStorage.setString('is_admin', '1');
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> adminLogout() async {
    _isAdmin = false;
    await MockStorage.setString('is_admin', '0');
    notifyListeners();
  }

  EcoBin? findBinByQr(String qr) {
    for (final b in _bins) {
      if (b.qrPayload == qr) return b;
    }
    final maybeId = qr.replaceAll('ECOTECH:BIN:', '');
    for (final b in _bins) {
      if (b.id == maybeId) return b;
    }
    return null;
  }

  EcoBin? findBinById(String id) {
    for (final b in _bins) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<EcoBin> createBin({required String title, required double lat, required double lng}) async {
    final id = 'bin_${DateTime.now().millisecondsSinceEpoch}';
    final bin = EcoBin(id: id, title: title, lat: lat, lng: lng, qrPayload: 'ECOTECH:BIN:$id', createdAt: DateTime.now());
    _bins = [bin, ..._bins];
    await MockStorage.setString('bins', EcoBin.encodeList(_bins));
    notifyListeners();
    return bin;
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Mock network delay

    _currentUser = EcoUser(name: name, email: email, points: 0);
    
    await MockStorage.setString('name', name);
    await MockStorage.setString('email', email);
    await MockStorage.setInt('points', 0);
    // Password is ignored for demo simplicity

    _isLoading = false;
    notifyListeners();
    return true;
  }
  
  void logout() async {
      _currentUser = null;
      _transactions.clear();
      await MockStorage.clear();
      notifyListeners();
  }

  Future<void> addPoints(int bottles, {EcoBin? bin, String? photoPath}) async {
    if (_currentUser == null) return;

    final earnedPoints = bottles * 10; // 10 points per bottle
    _currentUser!.points += earnedPoints;
    
    _transactions.insert(0, EcoTransaction(
      id: DateTime.now().toString(),
      title: bin == null ? 'Сдано $bottles бутылок' : 'Сдано $bottles бутылок • ${bin.title}',
      points: earnedPoints,
      date: DateTime.now(),
      isExpense: false,
      binId: bin?.id,
      bottles: bottles,
      photoPath: photoPath,
    ));

    await MockStorage.setInt('points', _currentUser!.points);
    notifyListeners();
  }

  Future<bool> purchase(EcoProduct product) async {
    if (_currentUser == null) return false;
    if (_currentUser!.points < product.pricePoints) return false;

    _currentUser!.points -= product.pricePoints;
     _transactions.insert(0, EcoTransaction(
      id: DateTime.now().toString(),
      title: 'Покупка: ${product.title}',
      points: product.pricePoints,
      date: DateTime.now(),
      isExpense: true,
    ));

    await MockStorage.setInt('points', _currentUser!.points);
    notifyListeners();
    return true;
  }
}
