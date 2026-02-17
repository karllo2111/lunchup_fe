import 'package:flutter/material.dart';
import '../../core/services/courier_service.dart';
import '../../models/order_model.dart';
import '../../models/courier_model.dart';
import 'widgets/courier_order_card.dart';
import 'courier_profile_page.dart';
import 'courier_order_detail_page.dart';
import 'courier_history_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CourierDashboard extends StatefulWidget {
  const CourierDashboard({super.key});

  @override
  State<CourierDashboard> createState() => _CourierDashboardState();
}

class _CourierDashboardState extends State<CourierDashboard> {
  int _selectedIndex = 0;
  bool _isOnline = true;
  final _historyKey = GlobalKey<CourierHistoryPageState>();

  void _setOnline(bool value) {
    setState(() {
      _isOnline = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _CourierHomePage(isOnline: _isOnline),
          CourierHistoryPage(key: _historyKey),
          CourierProfilePage(isOnline: _isOnline, onToggleOnline: _setOnline),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          // Reload history data when switching to History tab
          if (index == 1) {
            _historyKey.currentState?.reload();
          }
        },
        selectedItemColor: Colors.orange,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.delivery_dining),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'History',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

/// Home page content (tab pertama)
class _CourierHomePage extends StatefulWidget {
  final bool isOnline;

  const _CourierHomePage({required this.isOnline});

  @override
  State<_CourierHomePage> createState() => _CourierHomePageState();
}

class _CourierHomePageState extends State<_CourierHomePage> {
  bool _loading = true;
  String? _error;
  List<Order> _availableOrders = [];
  CourierDashboardData? _dashboardData;

  // Goal data
  double _goalTarget = 8000;
  double _goalCurrent = 0;
  double _goalOffset = 0;

  @override
  void initState() {
    super.initState();
    _loadGoalPrefs();
    _loadData();
  }

  Future<void> _loadGoalPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _goalTarget = prefs.getDouble('courier_goal_target') ?? 8000;
      _goalOffset = prefs.getDouble('courier_goal_offset') ?? 0;
    });
  }

  Future<void> _saveGoalTarget(double target) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('courier_goal_target', target);
  }

  Future<void> _resetGoal() async {
    final prefs = await SharedPreferences.getInstance();
    final totalRaw =
        double.tryParse(_dashboardData?.totalCompletedAmount ?? '0') ?? 0;
    await prefs.setDouble('courier_goal_offset', totalRaw);
    setState(() {
      _goalOffset = totalRaw;
      _goalCurrent = 0;
    });
  }

  void _showGoalDialog() {
    final controller = TextEditingController(
      text: _goalTarget.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Goal Target'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Target (Rp)',
            prefixText: 'Rp ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _resetGoal();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Goal berhasil direset!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value > 0) {
                setState(() {
                  _goalTarget = value;
                });
                _saveGoalTarget(value);
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final availableResponse = await CourierService.getAvailableOrders();
      final dashboard = await CourierService.getDashboard();

      setState(() {
        _availableOrders = availableResponse.availableOrders;
        _dashboardData = dashboard;

        final totalRaw = double.tryParse(dashboard.totalCompletedAmount) ?? 0;
        _goalCurrent = (totalRaw - _goalOffset).clamp(0, double.infinity);

        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openOrderDetail(Order order) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CourierOrderDetailPage(order: order),
      ),
    );

    // Always reload when coming back
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange,
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and notification
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'New Requests',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${_availableOrders.length} Order available nearby',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.notifications,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Goal and Status Row
                  Row(
                    children: [
                      // Goal Card
                      Expanded(
                        child: GestureDetector(
                          onTap: _showGoalDialog,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'GOAL',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Rp. ${_goalCurrent.toStringAsFixed(0)} / ${_goalTarget.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Status Card (display only, synced from profile)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'STATUS',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: widget.isOnline
                                          ? Colors.green
                                          : Colors.grey,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.isOnline ? 'Online' : 'Offline',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Orders List
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Error: $_error'),
                            ElevatedButton(
                              onPressed: _loadData,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _availableOrders.isEmpty
                    ? const Center(child: Text('Tidak ada order tersedia'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _availableOrders.length,
                        itemBuilder: (context, index) {
                          final order = _availableOrders[index];
                          return CourierOrderCard(
                            order: order,
                            onAccept: () => _openOrderDetail(order),
                            isEnabled: widget.isOnline,
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
