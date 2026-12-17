import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartstock_ai/models/item_model.dart';
import 'package:smartstock_ai/models/transaction_model.dart';
import 'package:smartstock_ai/screens/dashboard_screen.dart';
import 'package:smartstock_ai/screens/login_screen.dart';
import 'package:smartstock_ai/services/audio_service.dart';
import 'package:smartstock_ai/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AudioService().setMuted(true);
    await StorageService().init(forceReload: true);
    await StorageService().setActiveToko('Toko Pusat');
  });

  test('ItemModel default inventory test', () {
    final list = ItemModel.defaultInventory;
    expect(list.isNotEmpty, true);
    expect(list.any((i) => i.tokoId == 'Toko Pusat'), true);
    expect(list.any((i) => i.tokoId == 'Cabang 1'), true);
    expect(list.any((i) => i.tokoId == 'Cabang 2'), true);
  });

  test('ItemModel tokoId serialization test', () {
    const item = ItemModel(
      id: 'TEST-001',
      tokoId: 'Cabang 1',
      name: 'Test Barang',
      type: 'barcode',
      barcode: '12345678',
      category: 'Umum',
      stock: 10.0,
      minStock: 2.0,
      maxStock: 20.0,
      unit: 'pcs',
      img: '📦',
      price: 10000.0,
    );

    final json = item.toJson();
    expect(json['tokoId'], 'Cabang 1');

    final reconstructed = ItemModel.fromJson(json);
    expect(reconstructed.tokoId, 'Cabang 1');
    expect(reconstructed.name, 'Test Barang');
  });

  test('StorageService saveItems and loadItems persistence test', () async {
    final storage = StorageService();

    // 1. Initial load should populate default items
    final initialPusat = await storage.loadItems(tokoId: 'Toko Pusat');
    expect(initialPusat.isNotEmpty, true);

    // 2. Add an item to Cabang 1
    const newItem = ItemModel(
      id: 'TEST-CBG1-01',
      tokoId: 'Cabang 1',
      name: 'Minyak Goreng Sawit',
      type: 'barcode',
      barcode: '9988776655',
      category: 'Sembako',
      stock: 25.0,
      minStock: 5.0,
      maxStock: 50.0,
      unit: 'liter',
      img: '🛢️',
      price: 15000.0,
    );

    final addSuccess = await storage.addItem(newItem);
    expect(addSuccess, true);

    // 3. Verify item is in Cabang 1
    final cabang1Items = storage.getItems(tokoId: 'Cabang 1');
    expect(cabang1Items.any((i) => i.id == 'TEST-CBG1-01'), true);

    // 4. Verify item is NOT in Toko Pusat or Cabang 2
    final pusatItems = storage.getItems(tokoId: 'Toko Pusat');
    expect(pusatItems.any((i) => i.id == 'TEST-CBG1-01'), false);

    // 5. Simulate reload from persistent local storage
    final reloadedCabang1 = await storage.loadItems(tokoId: 'Cabang 1');
    expect(reloadedCabang1.any((i) => i.id == 'TEST-CBG1-01'), true);
  });

  test('TransactionModel serialization & StorageService multi-branch analytics test', () async {
    final storage = StorageService();
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    // Transaksi Toko Pusat hari ini
    final trxPusatToday = TransactionModel(
      id: 'TRX-1',
      tokoId: 'Toko Pusat',
      tanggal: now,
      items: const [
        TransactionItemModel(
          itemId: 'BRG-001',
          name: 'Indomie Goreng Spesial 85g',
          unit: 'pcs',
          img: '🍜',
          price: 3500.0,
          qty: 4.0,
        ),
        TransactionItemModel(
          itemId: 'BRG-003',
          name: 'Kopi Kapal Api Spesial Mix',
          unit: 'sachet',
          img: '☕',
          price: 2000.0,
          qty: 2.0,
        ),
      ],
      totalHarga: 18000.0,
    );

    // Transaksi Toko Pusat kemarin (mempengaruhi grafik 7 hari & top 5, bukan omzet hari ini)
    final trxPusatYesterday = TransactionModel(
      id: 'TRX-2',
      tokoId: 'Toko Pusat',
      tanggal: yesterday,
      items: const [
        TransactionItemModel(
          itemId: 'BRG-003',
          name: 'Kopi Kapal Api Spesial Mix',
          unit: 'sachet',
          img: '☕',
          price: 2000.0,
          qty: 10.0,
        ),
      ],
      totalHarga: 20000.0,
    );

    // Transaksi Cabang 1 hari ini (tidak boleh bocor ke Toko Pusat)
    final trxCabang1Today = TransactionModel(
      id: 'TRX-3',
      tokoId: 'Cabang 1',
      tanggal: now,
      items: const [
        TransactionItemModel(
          itemId: 'BRG-101',
          name: 'Indomie Goreng Spesial 85g',
          unit: 'pcs',
          img: '🍜',
          price: 3500.0,
          qty: 10.0,
        ),
      ],
      totalHarga: 35000.0,
    );

    await storage.addTransaction(trxPusatToday);
    await storage.addTransaction(trxPusatYesterday);
    await storage.addTransaction(trxCabang1Today);

    // Reload dari SharedPreferences
    await storage.loadTransactions();

    // Cek filter Toko Pusat
    expect(storage.getTodayOmzet(tokoId: 'Toko Pusat', referenceDate: now), 18000.0);
    expect(storage.getTodayTransactions(tokoId: 'Toko Pusat', referenceDate: now).length, 1);
    expect(storage.getTodayProductsSold(tokoId: 'Toko Pusat', referenceDate: now), 6.0);

    // Cek filter Cabang 1
    expect(storage.getTodayOmzet(tokoId: 'Cabang 1', referenceDate: now), 35000.0);
    expect(storage.getTodayTransactions(tokoId: 'Cabang 1', referenceDate: now).length, 1);

    // Cek 7 hari terakhir untuk Toko Pusat
    final sevenDays = storage.getSevenDaySales(tokoId: 'Toko Pusat', referenceDate: now);
    expect(sevenDays.length, 7);
    expect(sevenDays[6].totalOmzet, 18000.0); // Hari Ini
    expect(sevenDays[5].totalOmzet, 20000.0); // Kemarin

    // Cek Top Produk Terlaris Toko Pusat: Kopi (2 + 10 = 12) harus di rank 1, Indomie (4) rank 2
    final topPusat = storage.getTopSellingProducts(tokoId: 'Toko Pusat', limit: 5);
    expect(topPusat.length, 2);
    expect(topPusat.first.name, 'Kopi Kapal Api Spesial Mix');
    expect(topPusat.first.totalQtySold, 12.0);
  });

  testWidgets('DashboardScreen renders summary cards, 7-day chart, and top products', (tester) async {
    final storage = StorageService();
    await storage.setActiveToko('Toko Pusat');
    await storage.addTransaction(
      TransactionModel(
        id: 'TRX-UI-1',
        tokoId: 'Toko Pusat',
        tanggal: DateTime.now(),
        items: const [
          TransactionItemModel(
            itemId: 'BRG-001',
            name: 'Indomie Goreng Spesial 85g',
            unit: 'pcs',
            img: '🍜',
            price: 3500.0,
            qty: 5.0,
          ),
        ],
        totalHarga: 17500.0,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Ringkasan'), findsOneWidget);
    expect(find.text('Omzet Hari Ini'), findsOneWidget);
    expect(find.text('Transaksi Hari Ini'), findsOneWidget);
    expect(find.text('Produk Terjual'), findsOneWidget);
    expect(find.text('Stok Menipis'), findsOneWidget);
    expect(find.text('Penjualan 7 Hari Terakhir'), findsOneWidget);
    expect(find.text('Produk Terlaris'), findsOneWidget);
    expect(find.text('Indomie Goreng Spesial 85g'), findsOneWidget);
  });

  test('Karyawan per cabang isolation & Admin Dashboard cross-branch sync test', () async {
    final storage = StorageService();

    // 1. Simulasi karyawan1 login -> Cabang 1
    await storage.setActiveToko('Cabang 1');

    // Pastikan barcode eksklusif Toko Pusat ('8999999052028' ada di Cabang 1, tapi 'CRH-8496' Cabai hanya di Toko Pusat)
    expect(storage.getItemByBarcode('CRH-8496'), isNull);
    expect(storage.getItemById('BRG-011'), isNull);

    // Tambah barang baru oleh karyawan1 (otomatis ke Cabang 1)
    const barangCabang1 = ItemModel(
      id: 'BRG-CBG1-99',
      tokoId: '', // harus terisi activeTokoId ('Cabang 1') secara otomatis
      name: 'Gula Pasir Cabang 1',
      type: 'barcode',
      barcode: '111222333444',
      category: 'Sembako',
      stock: 20.0,
      minStock: 5.0,
      maxStock: 50.0,
      unit: 'kg',
      img: '🍚',
      price: 16000.0,
    );
    expect(await storage.addItem(barangCabang1), true);

    // Transaksi oleh karyawan1 (otomatis ke Cabang 1)
    await storage.addTransaction(
      TransactionModel(
        id: 'TRX-CBG1-99',
        tokoId: storage.activeTokoId,
        tanggal: DateTime.now(),
        items: const [
          TransactionItemModel(
            itemId: 'BRG-CBG1-99',
            name: 'Gula Pasir Cabang 1',
            unit: 'kg',
            img: '🍚',
            price: 16000.0,
            qty: 2.0,
          ),
        ],
        totalHarga: 32000.0,
      ),
    );

    // 2. Simulasi karyawan2 login -> Cabang 2
    await storage.setActiveToko('Cabang 2');
    expect(storage.getItemById('BRG-CBG1-99'), isNull);
    await storage.addTransaction(
      TransactionModel(
        id: 'TRX-CBG2-99',
        tokoId: storage.activeTokoId,
        tanggal: DateTime.now(),
        items: const [
          TransactionItemModel(
            itemId: 'BRG-201',
            name: 'Indomie Goreng Spesial 85g',
            unit: 'pcs',
            img: '🍜',
            price: 3500.0,
            qty: 3.0,
          ),
        ],
        totalHarga: 10500.0,
      ),
    );

    // 3. Simulasi Admin memilih Cabang 1 di Dashboard
    await storage.setActiveToko('Cabang 1');
    expect(storage.getItems().any((i) => i.id == 'BRG-CBG1-99'), true);
    expect(storage.getTodayOmzet(), 32000.0);
    expect(storage.getTopSellingProducts().first.name, 'Gula Pasir Cabang 1');

    // 4. Simulasi Admin berpindah ke Cabang 2 di Dashboard
    await storage.setActiveToko('Cabang 2');
    expect(storage.getItems().any((i) => i.id == 'BRG-CBG1-99'), false);
    expect(storage.getTodayOmzet(), 10500.0);
    expect(storage.getTopSellingProducts().first.name, 'Indomie Goreng Spesial 85g');
  });

  testWidgets('LoginScreen displays all 4 branch accounts & opens Admin branch dialog', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('admin / admin123'), findsOneWidget);
    expect(find.text('karyawan / karyawan123'), findsOneWidget);
    expect(find.text('karyawan1 / karyawan123'), findsOneWidget);
    expect(find.text('karyawan2 / karyawan123'), findsOneWidget);

    // Ketuk chip Admin lalu ketuk Masuk ke Sistem
    await tester.ensureVisible(find.text('admin / admin123'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('admin / admin123'));
    await tester.pump();
    await tester.ensureVisible(find.text('Masuk ke Sistem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk ke Sistem'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Memastikan dialog pilih cabang muncul
    expect(find.text('Pilih Cabang Operasional'), findsOneWidget);
    expect(find.text('Toko Pusat'), findsOneWidget);
    expect(find.text('Cabang 1'), findsOneWidget);
    expect(find.text('Cabang 2'), findsOneWidget);
  });
}
