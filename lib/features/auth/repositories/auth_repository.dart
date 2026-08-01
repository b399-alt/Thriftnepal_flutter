import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/dio_error_handler.dart';
import '../../../core/storage/token_storage.dart';
import '../models/user_model.dart';

class AuthRepository {
  final Dio dio;
  final TokenStorage tokenStorage;

  AuthRepository({required this.dio, required this.tokenStorage});

  Future<Either<Failure, UserModel>> login(String email, String password) async {
    try {
      final response = await dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(data);
      await _saveSession(user, data['token'] as String);
      return Right(user);
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, UserModel>> register(
    String name,
    String email,
    String password,
    String role,
  ) async {
    try {
      final response = await dio.post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      });
      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(data);
      await _saveSession(user, data['token'] as String);
      return Right(user);
    } on DioException catch (e) {
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, UserModel>> getCurrentUser() async {
    try {
      final response = await dio.get('/auth/me');
      return Right(UserModel.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await tokenStorage.clear();
        return Left(AuthFailure(resolveDioErrorMessage(e)));
      }
      return Left(ServerFailure(resolveDioErrorMessage(e)));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, UserModel?>> getCachedUser() async {
    try {
      final json = await tokenStorage.getUserJson();
      if (json == null) return const Right(null);
      return Right(UserModel.fromJson(jsonDecode(json) as Map<String, dynamic>));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  Future<bool> hasToken() async => (await tokenStorage.getToken()) != null;

  Future<Either<Failure, void>> logout() async {
    try {
      await tokenStorage.clear();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  Future<void> _saveSession(UserModel user, String token) async {
    await tokenStorage.saveToken(token);
    await tokenStorage.saveUserJson(jsonEncode(user.toJson()));
  }
}
