
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.login(
        username: username,
        password: password,
      );

      return Right(user);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return const Left(
          NetworkFailure(
            'Please check your internet connection',
          ),
        );
      }

      final statusCode = e.response?.statusCode;

      if (statusCode == 400 || statusCode == 401) {
        return const Left(
          ServerFailure('Invalid username or password'),
        );
      }

      return Left(
        ServerFailure(
          e.response?.data?['message']?.toString() ??
              'Something went wrong',
        ),
      );
    } catch (e) {
      return const Left(
        ServerFailure('Unexpected error occurred'),
      );
    }
  }

  @override
  Future<Either<Failure, User>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String username,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        username: username,
        password: password,
      );

      return Right(user);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return const Left(
          NetworkFailure(
            'Please check your internet connection',
          ),
        );
      }

      return Left(
        ServerFailure(
          e.response?.data?['message']?.toString() ??
              'Registration failed',
        ),
      );
    } catch (e) {
      return const Left(
        ServerFailure('Unexpected error occurred'),
      );
    }
  }
}
