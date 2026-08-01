import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/dio_error_handler.dart';
import '../models/order_model.dart';

class OrderRepository {
  final Dio dio;

  OrderRepository({required this.dio});

  Future<Either<Failure, OrderModel>> createOrder(String itemId) async {
    try {
      final response = await dio.post('/orders', data: {'itemId': itemId});
      return Right(OrderModel.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<OrderModel>>> getMyOrders() async {
    try {
      final response = await dio.get('/orders/mine');
      final orders =
          (response.data as List<dynamic>).map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
      return Right(orders);
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, OrderModel>> cancelOrder(String id) async {
    try {
      final response = await dio.patch('/orders/$id/cancel');
      return Right(OrderModel.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
