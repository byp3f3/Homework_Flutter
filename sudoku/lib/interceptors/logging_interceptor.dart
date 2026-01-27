import 'package:dio/dio.dart';

class LoggingInterceptor extends Interceptor {

  @override
  void onRequest (RequestOptions options, RequestInterceptorHandler handler) {
    print ('REQUEST[${options.method}] => PATH: ${options. path}');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('RESPONSE[${response. statusCode}] => PATH: ${response. requestOptions. path}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print ('ERROR[${err.message}] => PATH: ${err. requestOptions.path}');
    super.onError(err, handler);
  }
  
}