import 'order_model.dart';

/// Response dari /jastiper/orders/available
class AvailableOrdersResponse {
  final List<Order> availableOrders;
  final int totalAvailable;

  AvailableOrdersResponse({
    required this.availableOrders,
    required this.totalAvailable,
  });

  factory AvailableOrdersResponse.fromJson(Map<String, dynamic> json) {
    final paginatedOrders = json['available_orders'];
    final List<Order> orders = (paginatedOrders['data'] as List)
        .map((e) => Order.fromJson(e))
        .toList();

    return AvailableOrdersResponse(
      availableOrders: orders,
      totalAvailable: json['total_available'] ?? 0,
    );
  }
}

/// Dashboard data untuk jastiper
class CourierDashboardData {
  final int availableOrders;
  final int activeDeliveries;
  final String totalEarnings;
  final String totalCompletedAmount;
  final String message;

  CourierDashboardData({
    required this.availableOrders,
    required this.activeDeliveries,
    required this.totalEarnings,
    required this.totalCompletedAmount,
    required this.message,
  });

  factory CourierDashboardData.fromJson(Map<String, dynamic> json) {
    return CourierDashboardData(
      availableOrders: json['available_orders'] ?? 0,
      activeDeliveries: json['active_deliveries'] ?? 0,
      totalEarnings: json['total_earnings']?.toString() ?? '0',
      totalCompletedAmount: json['total_completed_amount']?.toString() ?? '0',
      message: json['message'] ?? '',
    );
  }
}

/// Earnings summary untuk jastiper
class CourierEarnings {
  final EarningsSummary summary;
  final List<DeliveryHistoryItem> history;

  CourierEarnings({required this.summary, required this.history});

  factory CourierEarnings.fromJson(Map<String, dynamic> json) {
    final historyData = json['history'];
    List<DeliveryHistoryItem> items = [];
    if (historyData != null) {
      final list = historyData is Map ? historyData['data'] : historyData;
      if (list is List) {
        items = list.map((e) => DeliveryHistoryItem.fromJson(e)).toList();
      }
    }
    return CourierEarnings(
      summary: EarningsSummary.fromJson(json['summary']),
      history: items,
    );
  }
}

class EarningsSummary {
  final String totalEarnings;
  final String monthEarnings;
  final int totalDeliveries;

  EarningsSummary({
    required this.totalEarnings,
    required this.monthEarnings,
    required this.totalDeliveries,
  });

  factory EarningsSummary.fromJson(Map<String, dynamic> json) {
    return EarningsSummary(
      totalEarnings: json['total_earnings']?.toString() ?? '0',
      monthEarnings: json['month_earnings']?.toString() ?? '0',
      totalDeliveries: json['total_deliveries'] ?? 0,
    );
  }
}

class DeliveryHistoryItem {
  final int id;
  final int jastiperId;
  final int orderId;
  final String commission;
  final String deliveredAt;
  final String? orderCode;
  final String? customerName;

  DeliveryHistoryItem({
    required this.id,
    required this.jastiperId,
    required this.orderId,
    required this.commission,
    required this.deliveredAt,
    this.orderCode,
    this.customerName,
  });

  factory DeliveryHistoryItem.fromJson(Map<String, dynamic> json) {
    final order = json['order'] as Map<String, dynamic>?;
    return DeliveryHistoryItem(
      id: json['id'] ?? 0,
      jastiperId: json['jastiper_id'] ?? 0,
      orderId: json['order_id'] ?? 0,
      commission: json['commission']?.toString() ?? '0',
      deliveredAt: json['delivered_at']?.toString() ?? '',
      orderCode: order?['order_code']?.toString(),
      customerName: order?['user']?['username']?.toString(),
    );
  }
}
