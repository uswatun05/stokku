import 'cart_item_model.dart';

/// Snapshot item barang yang terjual dalam satu transaksi kasir.
class TransactionItemModel {
  final String itemId;
  final String name;
  final String unit;
  final String img;
  final double price;
  final double qty;

  const TransactionItemModel({
    required this.itemId,
    required this.name,
    required this.unit,
    this.img = '📦',
    required this.price,
    required this.qty,
  });

  double get subtotal => price * qty;

  factory TransactionItemModel.fromCartItem(CartItemModel cartItem) {
    return TransactionItemModel(
      itemId: cartItem.item.id,
      name: cartItem.item.name,
      unit: cartItem.item.unit,
      img: cartItem.item.img,
      price: cartItem.item.price,
      qty: cartItem.qty,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'name': name,
      'unit': unit,
      'img': img,
      'price': price,
      'qty': qty,
    };
  }

  Map<String, dynamic> toMap() => toJson();

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) {
    return TransactionItemModel(
      itemId: json['itemId'] as String? ?? '',
      name: json['name'] as String? ?? 'Produk',
      unit: json['unit'] as String? ?? 'pcs',
      img: json['img'] as String? ?? '📦',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      qty: (json['qty'] as num?)?.toDouble() ?? 1.0,
    );
  }

  factory TransactionItemModel.fromMap(Map<String, dynamic> map) =>
      TransactionItemModel.fromJson(map);
}

/// Model Riwayat Transaksi Penjualan Kasir (Multi-Cabang & Persistent).
class TransactionModel {
  final String id;
  final String tokoId;
  final DateTime tanggal;
  final List<TransactionItemModel> items;
  final double totalHarga;

  const TransactionModel({
    required this.id,
    this.tokoId = 'Toko Pusat',
    required this.tanggal,
    required this.items,
    required this.totalHarga,
  });

  DateTime get timestamp => tanggal;

  /// Total kuantitas produk yang terjual pada transaksi ini.
  double get totalQty => items.fold(0.0, (sum, item) => sum + item.qty);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tokoId': tokoId,
      'tanggal': tanggal.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
      'totalHarga': totalHarga,
    };
  }

  Map<String, dynamic> toMap() => toJson();

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['tanggal'] ?? json['timestamp'];
    return TransactionModel(
      id: json['id'] as String? ?? 'TRX-${DateTime.now().millisecondsSinceEpoch}',
      tokoId: json['tokoId'] as String? ?? 'Toko Pusat',
      tanggal: rawDate != null
          ? DateTime.tryParse(rawDate.toString()) ?? DateTime.now()
          : DateTime.now(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => TransactionItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalHarga: (json['totalHarga'] as num?)?.toDouble() ?? 0.0,
    );
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) =>
      TransactionModel.fromJson(map);
}

/// Ringkasan omzet harian untuk grafik penjualan 7 hari terakhir.
class DailySalesSummary {
  final DateTime date;
  final String dayLabel;
  final double totalOmzet;
  final int transactionCount;

  const DailySalesSummary({
    required this.date,
    required this.dayLabel,
    required this.totalOmzet,
    required this.transactionCount,
  });
}

/// Agregasi penjualan per produk untuk daftar Produk Terlaris (Top 5).
class TopProductSummary {
  final String itemId;
  final String name;
  final String unit;
  final String img;
  final double totalQtySold;
  final double totalRevenue;

  const TopProductSummary({
    required this.itemId,
    required this.name,
    required this.unit,
    required this.img,
    required this.totalQtySold,
    required this.totalRevenue,
  });
}

