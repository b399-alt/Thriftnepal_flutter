import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';

import '../../../core/constants/hive_constants.dart';
import '../../../core/errors/failures.dart';
import '../../../core/network/dio_error_handler.dart';
import '../models/item_model.dart';
import '../models/recently_viewed_model.dart';

class ItemRepository {
  final Dio dio;
  final Box<ItemModel> cacheBox;
  final Box<RecentlyViewedModel> recentlyViewedBox;

  ItemRepository({required this.dio, required this.cacheBox, required this.recentlyViewedBox});

  Future<Either<Failure, List<ItemModel>>> getItems({
    String? category,
    String? condition,
    String? status,
    String? query,
  }) async {
    final isDefaultBrowse = category == null && condition == null && status == null && query == null;
    try {
      final response = await dio.get('/items', queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
        if (condition != null && condition.isNotEmpty) 'condition': condition,
        if (status != null && status.isNotEmpty) 'status': status,
        if (query != null && query.isNotEmpty) 'q': query,
      });
      final items = (response.data as List<dynamic>)
          .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (isDefaultBrowse) await _cacheItems(items);
      return Right(items);
    } catch (e) {
      // Offline or unreachable: fall back to cached items, filtered the same
      // way the backend would have filtered them.
      return _fallbackToCache(e, category: category, condition: condition, status: status, query: query);
    }
  }

  Either<Failure, List<ItemModel>> _fallbackToCache(
    Object e, {
    String? category,
    String? condition,
    String? status,
    String? query,
  }) {
    final cached = cacheBox.values
        .where((item) => item.matchesFilters(category: category, condition: condition, status: status, query: query))
        .toList();
    if (cached.isNotEmpty) return Right(cached);
    final message = e is DioException ? resolveDioErrorMessage(e) : e.toString();
    return Left(ServerFailure(message));
  }

  Future<Either<Failure, List<ItemModel>>> getMyItems() async {
    try {
      final response = await dio.get('/items/mine');
      final items = (response.data as List<dynamic>)
          .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return Right(items);
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, ItemModel>> getItemById(String id) async {
    try {
      final response = await dio.get('/items/$id');
      return Right(ItemModel.fromJson(response.data as Map<String, dynamic>));
    } catch (e) {
      final cached = cacheBox.get(id);
      if (cached != null) return Right(cached);
      final message = e is DioException ? resolveDioErrorMessage(e) : e.toString();
      return Left(ServerFailure(message));
    }
  }

  Future<Either<Failure, ItemModel>> createItem({
    required String title,
    required String description,
    required String category,
    String? condition,
    String? size,
    required double price,
    String? imageUrl,
  }) async {
    try {
      final body = ItemModel.toCreateJson(
        title: title,
        description: description,
        category: category,
        condition: condition,
        size: size,
        price: price,
        imageUrl: imageUrl,
      );
      final response = await dio.post('/items', data: body);
      return Right(ItemModel.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, ItemModel>> updateItem(String id, Map<String, dynamic> updates) async {
    try {
      final response = await dio.put('/items/$id', data: updates);
      return Right(ItemModel.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, void>> deleteItem(String id) async {
    try {
      await dio.delete('/items/$id');
      return const Right(null);
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<ItemModel>>> getCachedItems() async {
    try {
      return Right(cacheBox.values.toList());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  Future<void> _cacheItems(List<ItemModel> items) async {
    await cacheBox.clear();
    await cacheBox.putAll({for (final item in items) item.id: item});
  }

  Future<Either<Failure, void>> recordRecentlyViewed(ItemModel item) async {
    try {
      await recentlyViewedBox.put(item.id, RecentlyViewedModel(item: item, viewedAt: DateTime.now()));

      if (recentlyViewedBox.length > HiveConstants.maxRecentlyViewed) {
        final entries = recentlyViewedBox.toMap().entries.toList()
          ..sort((a, b) => a.value.viewedAt.compareTo(b.value.viewedAt));
        final excess = entries.length - HiveConstants.maxRecentlyViewed;
        for (var i = 0; i < excess; i++) {
          await recentlyViewedBox.delete(entries[i].key);
        }
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<ItemModel>>> getRecentlyViewed() async {
    try {
      final entries = recentlyViewedBox.values.toList()..sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
      return Right(entries.map((e) => e.item).toList());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
