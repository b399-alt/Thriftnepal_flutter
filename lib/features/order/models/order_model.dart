import 'package:equatable/equatable.dart';
import '../../item/models/item_model.dart';

class OrderModel extends Equatable {
  final String id;
  final String buyerId;
  final ItemModel? item;
  final double priceAtPurchase;
  final String status;
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.buyerId,
    this.item,
    required this.priceAtPurchase,
    required this.status,
    this.createdAt,
  });

  bool get isCancelled => status == 'cancelled';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final buyer = json['buyer'];
    String buyerId = '';
    if (buyer is Map<String, dynamic>) {
      buyerId = buyer['_id'] as String? ?? '';
    } else if (buyer is String) {
      buyerId = buyer;
    }

    final itemJson = json['item'];
    ItemModel? item;
    if (itemJson is Map<String, dynamic>) {
      item = ItemModel.fromJson(itemJson);
    }

    return OrderModel(
      id: json['_id'] as String,
      buyerId: buyerId,
      item: item,
      priceAtPurchase: (json['priceAtPurchase'] as num).toDouble(),
      status: json['status'] as String? ?? 'pending',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [id, buyerId, item, priceAtPurchase, status, createdAt];
}
