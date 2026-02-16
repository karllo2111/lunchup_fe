import 'package:flutter/material.dart';
import '../../models/cart_model.dart';
import '../../core/services/cart_service.dart';
import '../../core/services/user_order_service.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  List<CartItem> _items = [];
  bool _loading = true;
  String? _error;
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _processing = false;
  bool _success = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await CartService.getCart();
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  double get _total {
    return _items.fold(
      0,
      (sum, i) => sum + (double.parse(i.product.price) * i.quantity),
    );
  }

  Future<void> _checkout() async {
    if (_addressCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Alamat harus diisi")));
      return;
    }

    setState(() => _processing = true);
    try {
      await UserOrderService.checkout(
        deliveryAddress: _addressCtrl.text,
        notes: _notesCtrl.text,
      );

      // Clear cart on server
      try {
        await CartService.clearCart();
      } catch (e) {
        // Ignore error if clearing fails, order is already placed
        print("Clear cart failed: $e");
      }

      // Show success animation
      setState(() {
        _success = true;
        _items.clear(); // Clear local items
      });

      // Delay then navigate back to home or orders
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        // Redirect to Home (UserDashboard) and remove previous routes to ensure fresh state
        Navigator.pushNamedAndRemoveUntil(context, '/user', (route) => false);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal checkout: $e"),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pembayaran")),
      body: Stack(
        children: [
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(child: Text("Error: $_error"))
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// PREVIEW ITEMS
                            const Text(
                              "Pesanan Anda",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ..._items.map(
                              (i) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "${i.quantity}x ${i.product.name}",
                                      ),
                                    ),
                                    Text(
                                      "Rp ${(double.parse(i.product.price) * i.quantity).toStringAsFixed(0)}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Total",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  "Rp ${_total.toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            /// FORM
                            const Text(
                              "Alamat Pengiriman",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _addressCtrl,
                              decoration: const InputDecoration(
                                hintText: "Contoh: Jl. Merpati No 5",
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Catatan (Opsional)",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _notesCtrl,
                              decoration: const InputDecoration(
                                hintText: "Contoh: Jangan terlalu pedas",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    /// BOTTOM BUTTON
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _processing
                              ? null
                              : () {
                                  if (_addressCtrl.text.length < 10) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Alamat pengiriman minimal 10 karakter",
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                    return;
                                  }
                                  _checkout();
                                },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _processing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text("Checkout Sekarang"),
                        ),
                      ),
                    ),
                  ],
                ),

          /// SUCCESS OVERLAY
          if (_success)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  margin: const EdgeInsets.all(32),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 80,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Success!",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text("Pesanan Anda berhasil dibuat."),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
