import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/transaction_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  int _selectedBarIndex = 6; // Default highlight: Hari Ini (index ke-6)

  double _todayOmzet = 0.0;
  int _todayTransactionsCount = 0;
  double _todayProductsSold = 0.0;
  int _lowStockCount = 0;
  int _totalBranchTransactions = 0;
  List<DailySalesSummary> _sevenDaySales = [];
  List<TopProductSummary> _topProducts = [];

  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    StorageService().activeTokoNotifier.addListener(_onDataUpdated);
    StorageService().dataRevisionNotifier.addListener(_syncFromCache);
  }

  @override
  void dispose() {
    StorageService().activeTokoNotifier.removeListener(_onDataUpdated);
    StorageService().dataRevisionNotifier.removeListener(_syncFromCache);
    super.dispose();
  }

  void _onDataUpdated() {
    if (mounted) {
      _syncFromCache();
    }
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      StorageService().loadItems(),
      StorageService().loadTransactions(),
    ]);
    if (!mounted) return;
    _syncFromCache();
    setState(() => _isLoading = false);
  }

  void _syncFromCache() {
    if (!mounted) return;
    final storage = StorageService();
    final tokoId = storage.activeTokoId;
    final todayTrxs = storage.getTodayTransactions(tokoId: tokoId);
    final sevenDays = storage.getSevenDaySales(tokoId: tokoId);
    final top5 = storage.getTopSellingProducts(tokoId: tokoId, limit: 5);

    setState(() {
      _todayOmzet = storage.getTodayOmzet(tokoId: tokoId);
      _todayTransactionsCount = todayTrxs.length;
      _todayProductsSold = storage.getTodayProductsSold(tokoId: tokoId);
      _lowStockCount = storage.getLowStockCount(tokoId: tokoId);
      _totalBranchTransactions = storage.getTransactions(tokoId: tokoId).length;
      _sevenDaySales = sevenDays;
      _topProducts = top5;
      if (_selectedBarIndex >= _sevenDaySales.length) {
        _selectedBarIndex = max(0, _sevenDaySales.length - 1);
      }
    });
  }

  Future<void> _handleSeedDemoTransactions() async {
    await StorageService().seedSampleTransactionsForBranch(
      tokoId: StorageService().activeTokoId,
    );
    await AudioService().playSuccess();
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✅ Data simulasi 7 hari dibuat untuk ${StorageService().activeTokoName}.',
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _formatQty(double qty) {
    return qty % 1 == 0 ? qty.toInt().toString() : qty.toStringAsFixed(1);
  }

  String _formatCompactRupiah(double value) {
    if (value <= 0) return '0';
    if (value >= 1000000) {
      final jt = value / 1000000;
      return '${jt.toStringAsFixed(jt >= 10 ? 0 : 1).replaceAll('.0', '')}jt';
    }
    if (value >= 1000) {
      return '${(value / 1000).round()}rb';
    }
    return value.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617), // slate-950
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
            )
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              color: const Color(0xFF10B981),
              backgroundColor: const Color(0xFF0F172A),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. BANNER CABANG & TANGGAL AKTIF
                    _buildBranchBanner(),

                    const SizedBox(height: 12),

                    // 2. GRID 2x2: 4 KARTU RINGKASAN UTAMA
                    _buildSummaryGrid(),

                    const SizedBox(height: 16),

                    // 3. GRAFIK PENJUALAN 7 HARI TERAKHIR (BATANG SEDERHANA)
                    _buildSevenDayChartCard(),

                    const SizedBox(height: 16),

                    // 4. DAFTAR PRODUK TERLARIS (TOP 5)
                    _buildTopProductsCard(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBranchBanner() {
    final activeToko = StorageService().activeTokoName;
    final dateStr = DateFormat('dd/MM/yyyy').format(DateTime.now());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    LucideIcons.barChart3,
                    color: Color(0xFF10B981),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dashboard Ringkasan',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        'Cabang: $activeToko • $dateStr',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              '$_totalBranchTransactions Struk',
              style: const TextStyle(
                color: Color(0xFF7DD3FC),
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryGrid() {
    final lowStockAccent =
        _lowStockCount > 0 ? const Color(0xFFF59E0B) : const Color(0xFF10B981);

    final cards = [
      _SummaryMetricCardData(
        title: 'Omzet Hari Ini',
        value: _currencyFormatter.format(_todayOmzet),
        subtitle: 'Pendapatan kotor',
        icon: LucideIcons.wallet,
        accentColor: const Color(0xFF10B981),
      ),
      _SummaryMetricCardData(
        title: 'Transaksi Hari Ini',
        value: '$_todayTransactionsCount',
        subtitle: 'Nota selesai',
        icon: LucideIcons.receipt,
        accentColor: const Color(0xFF38BDF8),
      ),
      _SummaryMetricCardData(
        title: 'Produk Terjual',
        value: _formatQty(_todayProductsSold),
        subtitle: 'Unit keluar hari ini',
        icon: LucideIcons.shoppingBag,
        accentColor: const Color(0xFF818CF8),
      ),
      _SummaryMetricCardData(
        title: 'Stok Menipis',
        value: '$_lowStockCount SKU',
        subtitle: _lowStockCount > 0 ? 'Perlu segera kulak' : 'Semua stok aman',
        icon: LucideIcons.alertTriangle,
        accentColor: lowStockAccent,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 118,
      ),
      itemBuilder: (context, index) => _buildMetricCard(cards[index]),
    );
  }

  Widget _buildMetricCard(_SummaryMetricCardData card) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: card.accentColor.withValues(alpha: 0.28),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  card.title,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: card.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(card.icon, color: card.accentColor, size: 15),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  card.value,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    shadows: [
                      Shadow(
                        color: card.accentColor.withValues(alpha: 0.2),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                card.subtitle,
                style: TextStyle(
                  color: card.accentColor.withValues(alpha: 0.85),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSevenDayChartCard() {
    final maxOmzet = _sevenDaySales.fold<double>(
      0.0,
      (currMax, day) => max(currMax, day.totalOmzet),
    );
    final totalSevenDayOmzet = _sevenDaySales.fold<double>(
      0.0,
      (sum, day) => sum + day.totalOmzet,
    );
    final selectedDay = _sevenDaySales.isNotEmpty
        ? _sevenDaySales[_selectedBarIndex]
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Grafik
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.trendingUp,
                        color: Color(0xFF10B981),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Penjualan 7 Hari Terakhir',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            'Total 7 hari: ${_currencyFormatter.format(totalSevenDayOmzet)}',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 10.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (totalSevenDayOmzet == 0)
                TextButton.icon(
                  onPressed: _handleSeedDemoTransactions,
                  icon: const Icon(LucideIcons.sparkles, size: 13),
                  label: const Text(
                    'Simulasi',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF38BDF8),
                    backgroundColor: const Color(0xFF1E293B),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
            ],
          ),

          // Detail Bar Terpilih
          if (selectedDay != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${selectedDay.dayLabel} (${DateFormat('dd/MM').format(selectedDay.date)})',
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${_currencyFormatter.format(selectedDay.totalOmzet)} • ${selectedDay.transactionCount} trx',
                    style: const TextStyle(
                      color: Color(0xFF6EE7B7),
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Area Grafik Batang Native Flutter (7 Hari)
          SizedBox(
            height: 152,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(_sevenDaySales.length, (index) {
                final day = _sevenDaySales[index];
                final isSelected = index == _selectedBarIndex;
                final isToday = index == _sevenDaySales.length - 1;
                final double ratio =
                    maxOmzet > 0 ? (day.totalOmzet / maxOmzet).clamp(0.0, 1.0) : 0.0;
                // Tinggi bar maksimal 96px, minimal 6px jika > 0 atau 4px jika 0
                final double barHeight =
                    day.totalOmzet > 0 ? max(10.0, ratio * 96.0) : 4.0;

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedBarIndex = index);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Label Nominal Ringkas di Atas Batang
                        Text(
                          _formatCompactRupiah(day.totalOmzet),
                          style: TextStyle(
                            color: isSelected
                                ? const Color(0xFF6EE7B7)
                                : const Color(0xFF94A3B8),
                            fontSize: 9.5,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),

                        // Track & Batang Grafik
                        Container(
                          height: 98,
                          alignment: Alignment.bottomCenter,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Container(
                            width: double.infinity,
                            height: 98,
                            alignment: Alignment.bottomCenter,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B).withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              width: double.infinity,
                              height: barHeight,
                              decoration: BoxDecoration(
                                gradient: day.totalOmzet <= 0
                                    ? null
                                    : LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: isSelected || isToday
                                            ? const [
                                                Color(0xFF34D399),
                                                Color(0xFF059669),
                                              ]
                                            : const [
                                                Color(0xFF38BDF8),
                                                Color(0xFF0284C7),
                                              ],
                                      ),
                                color: day.totalOmzet <= 0
                                    ? const Color(0xFF334155)
                                    : null,
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected
                                    ? Border.all(
                                        color: Colors.white.withValues(alpha: 0.65),
                                        width: 1.0,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Label Hari
                        Text(
                          isToday ? 'Hari Ini' : day.dayLabel,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isToday
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF94A3B8)),
                            fontSize: 9.5,
                            fontWeight: isSelected || isToday
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProductsCard() {
    final activeToko = StorageService().activeTokoName;
    final double maxSold =
        _topProducts.isNotEmpty ? _topProducts.first.totalQtySold : 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E293B)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      LucideIcons.trophy,
                      color: Color(0xFFF59E0B),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Produk Terlaris',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        'Top 5 penjualan terbanyak • $activeToko',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Top ${_topProducts.length}',
                  style: const TextStyle(
                    color: Color(0xFFF59E0B),
                    fontWeight: FontWeight.bold,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_topProducts.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.shoppingCart,
                    color: Color(0xFF64748B),
                    size: 28,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum ada transaksi penjualan di $activeToko.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Lakukan checkout di tab Kasir atau isi contoh data untuk melihat peringkat produk terlaris.',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            Column(
              children: List.generate(_topProducts.length, (index) {
                final product = _topProducts[index];
                final rank = index + 1;
                final double progress = maxSold > 0
                    ? (product.totalQtySold / maxSold).clamp(0.05, 1.0)
                    : 0.05;

                Color rankColor;
                switch (rank) {
                  case 1:
                    rankColor = const Color(0xFFF59E0B); // Emas
                    break;
                  case 2:
                    rankColor = const Color(0xFFCBD5E1); // Perak
                    break;
                  case 3:
                    rankColor = const Color(0xFFD97706); // Perunggu
                    break;
                  default:
                    rankColor = const Color(0xFF64748B);
                }

                return Container(
                  margin: EdgeInsets.only(
                    bottom: index == _topProducts.length - 1 ? 0 : 10,
                  ),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: rank == 1
                          ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
                          : const Color(0xFF334155),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Badge Peringkat
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: rankColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: rankColor.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          '#$rank',
                          style: TextStyle(
                            color: rankColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Ikon Emoji Produk
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          product.img,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Nama Produk & Bar Proporsi
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 5,
                                backgroundColor: const Color(0xFF0F172A),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  rank == 1
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFF10B981),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Omzet: ${_currencyFormatter.format(product.totalRevenue)}',
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Jumlah Terjual
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${_formatQty(product.totalQtySold)} ${product.unit}',
                              style: const TextStyle(
                                color: Color(0xFF6EE7B7),
                                fontWeight: FontWeight.bold,
                                fontSize: 11.5,
                              ),
                            ),
                            const Text(
                              'terjual',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

class _SummaryMetricCardData {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const _SummaryMetricCardData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });
}

