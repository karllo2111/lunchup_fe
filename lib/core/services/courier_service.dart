import '../network/dio_client.dart';
import '../../models/courier_model.dart';
import '../../models/order_model.dart';

class CourierService {
  /// GET AVAILABLE ORDERS (pending orders)
  static Future<AvailableOrdersResponse> getAvailableOrders() async {
    final res = await DioClient.client.get('/jastiper/orders/available');
    final data = res.data;

    if (data['success'] != true) {
      throw Exception('Gagal memuat pesanan tersedia');
    }

    return AvailableOrdersResponse.fromJson(data['data']);
  }

  /// ACCEPT ORDER
  static Future<Order> acceptOrder(int orderId) async {
    final res = await DioClient.client.post('/jastiper/orders/$orderId/accept');
    final data = res.data;

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Gagal menerima pesanan');
    }

    return Order.fromJson(data['data']);
  }

  /// GET ACTIVE DELIVERIES
  static Future<List<Order>> getActiveDeliveries() async {
    final res = await DioClient.client.get('/jastiper/orders/active');
    final data = res.data;

    if (data['success'] != true) {
      throw Exception('Gagal memuat pengiriman aktif');
    }

    final paginatedData = data['data'];
    final List<Order> orders = (paginatedData['data'] as List)
        .map((e) => Order.fromJson(e))
        .toList();

    return orders;
  }

  /// GET EARNINGS SUMMARY
  static Future<CourierEarnings> getEarnings() async {
    final res = await DioClient.client.get('/jastiper/earnings');
    final data = res.data;

    if (data['success'] != true) {
      throw Exception('Gagal memuat pendapatan');
    }

    return CourierEarnings.fromJson(data['data']);
  }

  /// GET DASHBOARD DATA
  static Future<CourierDashboardData> getDashboard() async {
    final res = await DioClient.client.get('/dashboard');
    final data = res.data;

    if (data['success'] != true) {
      throw Exception('Gagal memuat dashboard');
    }

    return CourierDashboardData.fromJson(data['data']);
  }

  /// UPDATE ORDER STATUS (delivered / completed)
  static Future<Order> updateOrderStatus(int orderId, String status) async {
    final res = await DioClient.client.put(
      '/jastiper/orders/$orderId/status',
      data: {'status': status},
    );
    final data = res.data;

    if (data['success'] != true) {
      throw Exception(data['message'] ?? 'Gagal update status');
    }

    return Order.fromJson(data['data']);
  }
}
