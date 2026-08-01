import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

enum OrderLoadStatus { initial, loading, loaded, error }

class OrderViewModel extends ChangeNotifier {
  final OrderRepository repository;

  OrderViewModel({required this.repository});

  OrderLoadStatus _status = OrderLoadStatus.initial;
  List<OrderModel> _orders = [];
  String? _errorMessage;
  bool _isCheckingOut = false;

  OrderLoadStatus get status => _status;
  List<OrderModel> get orders => _orders;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == OrderLoadStatus.loading;
  bool get isCheckingOut => _isCheckingOut;

  Future<void> loadMyOrders() async {
    _status = OrderLoadStatus.loading;
    notifyListeners();

    final result = await repository.getMyOrders();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _status = OrderLoadStatus.error;
        notifyListeners();
      },
      (orders) {
        _orders = orders;
        _status = OrderLoadStatus.loaded;
        notifyListeners();
      },
    );
  }

  /// Places one order per item id. Returns a map of itemId -> error message
  /// for the ones that failed (e.g. already sold); succeeded ones are omitted.
  Future<Map<String, String>> checkout(List<String> itemIds) async {
    _isCheckingOut = true;
    notifyListeners();

    final failures = <String, String>{};
    for (final itemId in itemIds) {
      final result = await repository.createOrder(itemId);
      result.fold(
        (failure) => failures[itemId] = failure.message,
        (_) {},
      );
    }

    _isCheckingOut = false;
    notifyListeners();
    return failures;
  }

  Future<bool> cancelOrder(String id) async {
    final result = await repository.cancelOrder(id);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (updatedOrder) {
        _orders = _orders.map((o) => o.id == id ? updatedOrder : o).toList();
        notifyListeners();
        return true;
      },
    );
  }
}
