import 'package:cryptocurrency/models/cryptocurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CryptoProvider with ChangeNotifier {
  static const String _dbName = 'cryptos.db';
  static const String _tableName = 'cryptocurrencies';
  Database? _database;
  List<Cryptocurrency> _cryptos = [];

  List<Cryptocurrency> get cryptos => [..._cryptos];

  CryptoProvider() {
    fetchFromApi(); // โหลดจาก API แทน fetch local
  }

  // กระบวนการที่ 2: การสร้างฐานข้อมูล
  Future<void> _initDatabase() async {
    if (_database != null) return;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            symbol TEXT,
            name TEXT,
            marketCap REAL,
            price REAL,
            circulatingSupply REAL,
            image TEXT,
            date TEXT,
            isUserAdded INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  // กระบวนการที่ 3: การ Insert
  Future<void> addCrypto(
    String symbol,
    String name,
    double marketCap,
    double price,
    double supply,
    DateTime date, {
    String? image,
  }) async {
    await _initDatabase();
    if (_database == null) return;

    final newCrypto = Cryptocurrency(
      symbol: symbol,
      name: name,
      marketCap: marketCap,
      price: price,
      circulatingSupply: supply,
      image: image,
      date: date,
      isUserAdded: 1,
    );

    final id = await _database!.insert(
      _tableName,
      newCrypto.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final insertedCrypto = Cryptocurrency(
      id: id,
      symbol: symbol,
      name: name,
      marketCap: marketCap,
      price: price,
      circulatingSupply: supply,
      image: image,
      date: date,
      isUserAdded: 1,
    );

    _cryptos.add(insertedCrypto);
    notifyListeners();
  }

  // กระบวนการที่ 4: การ Read
  Future<void> fetchAndSetCryptos() async {
    await _initDatabase();
    final dataList = await _database!.query(_tableName, orderBy: 'date DESC');
    _cryptos = dataList.map((item) => Cryptocurrency.fromMap(item)).toList();
    notifyListeners();
  }

  // กระบวนการที่ 5: การ Update
  Future<void> updateCrypto(int id, Cryptocurrency newCrypto) async {
    await _initDatabase();
    if (_database == null) return;

    final updatedCrypto = Cryptocurrency(
      id: id,
      symbol: newCrypto.symbol,
      name: newCrypto.name,
      marketCap: newCrypto.marketCap,
      price: newCrypto.price,
      circulatingSupply: newCrypto.circulatingSupply,
      image: newCrypto.image,
      date: newCrypto.date,
      isUserAdded: newCrypto.isUserAdded,
    );

    await _database!.update(
      _tableName,
      updatedCrypto.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );

    // อัปเดต memory list
    final index = _cryptos.indexWhere((c) => c.id == id);
    if (index >= 0) {
      _cryptos[index] = updatedCrypto;
      notifyListeners();
    }
  }

  // กระบวนการที่ 6: การ Delete
  Future<void> deleteCrypto(int id) async {
    await _initDatabase();
    if (_database == null) return;

    await _database!.delete(_tableName, where: 'id = ?', whereArgs: [id]);
    await fetchAndSetCryptos();
  }

  // ดึงข้อมูลจาก API (CoinGecko)
  Future<void> fetchFromApi() async {
    await _initDatabase();
    const url =
        'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=50&page=1&sparkline=false';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);

        final List<Cryptocurrency> fetched = data
            .where((coin) {
              final marketCap = (coin['market_cap'] ?? 0).toDouble();
              return marketCap > 1000000000;
            })
            .map((coin) {
              return Cryptocurrency(
                symbol: coin['symbol'].toString().toUpperCase(),
                name: coin['name'],
                marketCap: (coin['market_cap'] ?? 0).toDouble(),
                price: (coin['current_price'] ?? 0).toDouble(),
                circulatingSupply: (coin['circulating_supply'] ?? 0).toDouble(),
                image: coin['image'],
                date: DateTime.now(),
                isUserAdded: 0,
              );
            })
            .toList();

        await _database!.delete(
          _tableName,
          where: 'isUserAdded = ?',
          whereArgs: [0],
        );

        for (final c in fetched) {
          await _database!.insert(
            _tableName,
            c.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // update memory list
        await fetchAndSetCryptos();
        print('✅ ดึงข้อมูลจาก API สำเร็จ: ${_cryptos.length} รายการ');
      } else {
        print('⚠️ API error: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ API fetch error: $e');
    }
  }

  // จัดเรียงตามเกณฑ์ที่เลือก
  void sortCryptos(String criteria, {bool ascending = false}) {
    if (_cryptos.isEmpty) return;

    switch (criteria) {
      case 'price':
        _cryptos.sort(
          (a, b) => ascending
              ? a.price.compareTo(b.price)
              : b.price.compareTo(a.price),
        );
        break;
      case 'marketCap':
        _cryptos.sort(
          (a, b) => ascending
              ? a.marketCap.compareTo(b.marketCap)
              : b.marketCap.compareTo(a.marketCap),
        );
        break;
      case 'name':
        _cryptos.sort(
          (a, b) =>
              ascending ? a.name.compareTo(b.name) : b.name.compareTo(a.name),
        );
        break;
      default:
        break;
    }

    notifyListeners();
  }
}
