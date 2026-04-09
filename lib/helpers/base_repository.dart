import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:retry/retry.dart';

import '../models/base_response.dart';
import '../utils/constant.dart';
import 'exception_helper.dart';

class BaseRepository {
  final Dio dio = GetIt.I<Dio>();

  Future<BaseResponse> fetch(String api,
      {Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? headers,
      bool activateToast = true}) async {
    try {
      final box = await Hive.openLazyBox(boxUser);

      final token = await box.get(kToken);

      headers = headers ?? {};
      if (token != null) headers['Authorization'] = 'Bearer $token';

      final response = await retry(
        () => dio.get(
          api,
          queryParameters: queryParameters,
          options: Options(
            responseType: ResponseType.json,
            headers: headers,
          ),
        ),
        retryIf: (e) => e is SocketException || e is TimeoutException,
      );

      return BaseResponse(
        statusCode: response.statusCode,
        data: response.data['data'],
      );
    } on DioException catch (e) {
      return ExceptionHelper(e).catchException(activateToast: activateToast);
    }
  }

  Future<BaseResponse> post(String api,
      {Map<String, dynamic>? queryParameters,
      Object? data,
      Map<String, dynamic>? headers,
      bool activateToast = true}) async {
    try {
      final box = await Hive.openLazyBox(boxUser);

      final token = await box.get(kToken);

      headers = headers ?? {};
      if (token != null) headers['Authorization'] = 'Bearer $token';

      final response = await retry(
        () => dio.post(
          api,
          queryParameters: queryParameters,
          data: data,
          options: Options(
            responseType: ResponseType.json,
            headers: headers,
          ),
        ),
        retryIf: (e) => e is SocketException || e is TimeoutException,
      );

      return BaseResponse(
        statusCode: response.statusCode,
        data: response.data['data'],
      );
    } on DioException catch (e) {
      return ExceptionHelper(e).catchException(activateToast: activateToast);
    }
  }

  Future<BaseResponse> put(String api,
      {Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? data,
      Map<String, dynamic>? headers,
      bool activateToast = true}) async {
    try {
      final box = await Hive.openLazyBox(boxUser);

      final token = await box.get(kToken);

      headers = headers ?? {};
      if (token != null) headers['Authorization'] = 'Bearer $token';

      final response = await retry(
        () => dio.put(
          api,
          queryParameters: queryParameters,
          data: data,
          options: Options(
            responseType: ResponseType.json,
            headers: headers,
          ),
        ),
        retryIf: (e) => e is SocketException || e is TimeoutException,
      );

      return BaseResponse(
        statusCode: response.statusCode,
        data: response.data['data'],
      );
    } on DioException catch (e) {
      return ExceptionHelper(e).catchException(activateToast: activateToast);
    }
  }

  Future<BaseResponse> delete(String api,
      {Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? headers,
      bool activateToast = true}) async {
    try {
      final box = await Hive.openLazyBox(boxUser);

      final token = await box.get(kToken);

      headers = headers ?? {};
      if (token != null) headers['Authorization'] = 'Bearer $token';

      final response = await retry(
        () => dio.delete(
          api,
          queryParameters: queryParameters,
          options: Options(
            responseType: ResponseType.json,
            headers: headers,
          ),
        ),
        retryIf: (e) => e is SocketException || e is TimeoutException,
      );

      return BaseResponse(
        statusCode: response.statusCode,
        data: response.data['data'],
      );
    } on DioException catch (e) {
      return ExceptionHelper(e).catchException(activateToast: activateToast);
    }
  }
}
