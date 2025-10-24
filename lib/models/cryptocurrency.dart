class Cryptocurrency {
  final int? id;
  final String symbol;
  final String name;
  final double marketCap;
  final double price;
  final double circulatingSupply;
  final String? image;
  final DateTime date;
  final int isUserAdded; // 0 = จาก API, 1 = ผู้ใช้เพิ่ม

  Cryptocurrency({
    this.id,
    required this.symbol,
    required this.name,
    required this.marketCap,
    required this.price,
    required this.circulatingSupply,
    this.image,
    required this.date,
    this.isUserAdded = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'symbol': symbol,
      'name': name,
      'marketCap': marketCap,
      'price': price,
      'circulatingSupply': circulatingSupply,
      'image': image,
      'date': date.toIso8601String(),
      'isUserAdded': isUserAdded,
    };
  }

  factory Cryptocurrency.fromMap(Map<String, dynamic> map) {
    return Cryptocurrency(
      id: map['id'],
      symbol: map['symbol'],
      name: map['name'],
      marketCap: (map['marketCap'] as num).toDouble(),
      price: (map['price'] as num).toDouble(),
      circulatingSupply: (map['circulatingSupply'] as num).toDouble(),
      image: map['image'],
      date: map['date'] == null
          ? DateTime.now()
          : (map['date'] is int
                ? DateTime.fromMillisecondsSinceEpoch(map['date'])
                : DateTime.parse(map['date'])),
      isUserAdded: map['isUserAdded'] ?? 0,
    );
  }
}
