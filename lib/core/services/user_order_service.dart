import 'package:dio/dio.dart';
import '../network/dio_client.dart';

import '../../models/order_model.dart';

class UserOrderService {
  /// GET MY ORDERS
  static Future<Map<String, dynamic>> getMyOrders({int page = 1}) async {
    final res = await DioClient.client.get('/orders/my-orders?page=$page');
    final data = res.data;

    if (data['success'] != true) {
      throw Exception('Gagal memuat pesanan saya');
    }

    final paginatedData = data['data'];
    final List<Order> orders = (paginatedData['data'] as List)
        .map((e) => Order.fromJson(e))
        .toList();

    return {
      'orders': orders,
      'currentPage': paginatedData['current_page'],
      'lastPage': paginatedData['last_page'],
      'total': paginatedData['total'],
    };
  }

  /// GET ORDER DETAIL
  static Future<OrderDetail> getOrderDetail(int id) async {
    final res = await DioClient.client.get('/orders/$id');
    final data = res.data;

    if (data['success'] != true) {
      throw Exception('Gagal memuat detail pesanan');
    }

    return OrderDetail.fromJson(data['data']);
  }

  /// CHECKOUT
  static Future<void> checkout({
    required String deliveryAddress,
    required String notes,
  }) async {
    try {
      final res = await DioClient.client.post(
        '/orders/checkout',
        data: {'delivery_address': deliveryAddress, 'notes': notes},
      );

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Checkout gagal: ${res.statusMessage}');
      }
    } on DioException catch (e) {
      print("CHECKOUT ERROR: ${e.response?.data}");
      throw Exception(e.response?.data['message'] ?? 'Checkout gagal');
    }
  }
}
