import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/services/courier_service.dart';
import '../../models/courier_model.dart';

class CourierHistoryPage extends StatefulWidget {
  const CourierHistoryPage({super.key});

  @override
  State<CourierHistoryPage> createState() => CourierHistoryPageState();
}

class CourierHistoryPageState extends State<CourierHistoryPage> {
  bool _loading = true;
  String? _error;
  CourierEarnings? _earnings;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void reload() => _loadData();

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final earnings = await CourierService.getEarnings();
      setState(() {
        _earnings = earnings;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  /// Group history items by date label (Today, Yesterday, or date)
  Map<String, List<DeliveryHistoryItem>> _groupByDate(
    List<DeliveryHistoryItem> items,
  ) {
    final Map<String, List<DeliveryHistoryItem>> grouped = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final item in items) {
      DateTime? dt;
      try {
        dt = DateTime.parse(item.deliveredAt).toLocal();
      } catch (_) {}

      String label;
      if (dt == null) {
        label = 'Unknown';
      } else {
        final day = DateTime(dt.year, dt.month, dt.day);
        if (day == today) {
          label = 'Today';
        } else if (day == yesterday) {
          label = 'Yesterday';
        } else {
          label = DateFormat('MMM d, yyyy').format(dt);
        }
      }

      grouped.putIfAbsent(label, () => []);
      grouped[label]!.add(item);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _buildError()
          : _buildContent(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_error!, style: TextStyle(color: Colors.red[400])),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final summary = _earnings!.summary;
    final history = _earnings!.history;
    final grouped = _groupByDate(history);
    final totalEarnings =
        double.tryParse(summary.totalEarnings)?.toStringAsFixed(0) ?? '0';

    // Date range for header
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    final dateRange =
        '${DateFormat('MMM d').format(weekStart)} - ${DateFormat('MMM d').format(weekEnd)}';

    return Column(
      children: [
        // ── Orange Header ──
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFFF5A623),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Earnings',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_today,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    dateRange,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'TOTAL THIS WEEK',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp. $totalEarnings',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── History List ──
        Expanded(
          child: history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text(
                        'Belum ada riwayat pengiriman',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    itemCount: grouped.length,
                    itemBuilder: (context, sectionIndex) {
                      final dateLabel = grouped.keys.elementAt(sectionIndex);
                      final items = grouped[dateLabel]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (sectionIndex == 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Recent Activity',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (dateLabel == 'Today')
                                    Text(
                                      'Today',
                                      style: TextStyle(
                                        color: Colors.orange[600],
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          // Date section header (skip "Today" if first)
                          if (sectionIndex > 0 || dateLabel != 'Today')
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 8,
                              ),
                              child: Text(
                                dateLabel.toUpperCase(),
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),

                          // Items in this date section
                          ...items.map((item) => _buildHistoryCard(item)),
                        ],
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(DeliveryHistoryItem item) {
    final commission = double.tryParse(item.commission) ?? 0;
    DateTime? dt;
    try {
      dt = DateTime.parse(item.deliveredAt).toLocal();
    } catch (_) {}

    final timeStr = dt != null
        ? DateFormat('MMM d, HH:mm').format(dt)
        : 'Unknown';

    // Generate pseudo distance/time from order id
    final dist = '${(item.orderId % 5) + 1}.${item.orderId % 10} km';
    final deliveryMin = '${8 + (item.orderId % 20)} min delivery';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.fastfood, color: Colors.orange[400], size: 22),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.customerName ??
                      'Order #${item.orderCode ?? item.orderId}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$timeStr • $dist',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
                Text(
                  deliveryMin,
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),

          // Commission + Status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+Rp ${commission.toStringAsFixed(0)}',
                style: TextStyle(
                  color: Colors.green[600],
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'COMPLETED',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
