import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../models/base_response.dart';
import '../utils/constant.dart';

class ExceptionHelper<T> {
  final DioException e;
  ExceptionHelper(this.e);

  Future<BaseResponse<T>> catchException({bool activateToast = true}) async {
    String message = '';
    int statusCode = 0;

    await Sentry.captureException(e, stackTrace: e.stackTrace);

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Connection Timeout';
        statusCode = 500;
        break;
      case DioExceptionType.sendTimeout:
        message = 'Connection Timeout';
        statusCode = 500;
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Connection Timeout';
        statusCode = 500;
        break;
      case DioExceptionType.badCertificate:
        message = 'Connection Timeout';
        statusCode = 500;
        break;
      case DioExceptionType.connectionError:
        message = 'No Internet Connection';
        statusCode = 500;
        break;
      case DioExceptionType.badResponse:
        if (e.response == null) {
          return BaseResponse(
            message: 'Can\'t reach to the http server',
            statusCode: 0,
          );
        }
        final eResponse = e.response!;
        final statusCode = e.response!.statusCode;

        if (statusCode == 401) {
          if (eResponse.data['error'] is String) {
            message = eResponse.data['error'];
          } else if (eResponse.data['messages'] != null) {
            message = eResponse.data['messages'].first;
          }

          if (eResponse.requestOptions.path != '/api/v1/auth/login') {
            final box = await Hive.openLazyBox(boxUser);

            box.delete(kToken);
            GoRouter.of(GetIt.I<GoRouter>()
                    .routerDelegate
                    .navigatorKey
                    .currentState!
                    .context)
                .goNamed('login');
          }
        }

        if (eResponse.data['messages'] != null) {
          message = eResponse.data['messages'].first ??
              'Something is wrong, please try again';
        } else {
          message = eResponse.toString();
        }

      case DioExceptionType.cancel:
        message = 'Something is wrong, please try again';
        statusCode = 500;

        break;
      case DioExceptionType.unknown:
        if (e.error is SocketException) {
          message = 'Can\'t reach to the http server';
        } else {
          message = e.message ?? '';
        }
        statusCode = 500;

        break;
    }

    activateToast ? CustomToast.showToastError(message) : {};
    // statusCode >= 500 ? CustomToast.showToastError(message) : {};
    return BaseResponse(
      message: message,
      statusCode: statusCode,
      data: e.response?.data['errors'],
    );
  }
}
