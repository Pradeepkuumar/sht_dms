
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:dms_app/global.dart';

import '../../modules/login/model.dart';
import '../../routes/app_pages.dart';
import '../appStorage/appStorage.dart';

class ApiProvider extends GetxService {
  late Dio _dio;
  late LoginData user;
  String baseUrl = "https://dms.leglog.in/";

  Future<ApiProvider> init() async {
    user = AppStorage.getUser() ?? LoginData();
    baseUrl = AppStorage.getBaseUrl() ?? baseUrl;
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Accept-Encoding': 'identity', 
          'Connection': 'close',
          "type": '1',             
        },
      ),
    );

    /// SSL bypass 
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };

    /// Interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          user = AppStorage.getUser() ?? LoginData();
          if (user.token != null && user.token!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer ${user.token}';
          }
          // if(options.path.contains("VerifyQRPayment")){
          //   options.baseUrl = baseUrl2;
          // }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          if (e.response?.statusCode == 401) {
           utils.errorDialog("Your session has expired. You will be logged out in a few seconds. Please log in again.");
           Future.delayed(const Duration(seconds: 5),(){
               AppStorage.clearUser();
               Get.offAllNamed(Routes.LOGIN);
           });
          }
         
          debugPrint("❌ API ERROR: ${e.message}");
          return handler.next(e);
        },
      ),
    );

    return this;
  }

  /// Switches the API base URL after a client code is resolved via Firebase.
  void updateBaseUrl(String newBaseUrl) {
    baseUrl = newBaseUrl;
    _dio.options.baseUrl = newBaseUrl;
  }

  // ─────────────────────────────────────────────
  // GET
  // ─────────────────────────────────────────────
  Future<dynamic> getRequest(
    String endpoint, {
    Map<String, dynamic>?query,
  }) async {
    try {
      final response = await _dio.get(endpoint, queryParameters: query);
      if (kDebugMode) {
        print("Request Model : ${endpoint}--> ${jsonEncode(query)}");
        print("Response Body : ${jsonEncode(response.data)}");
      }
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ─────────────────────────────────────────────
  // POST 
  // ─────────────────────────────────────────────
  Future<dynamic> postRequest(
    String endpoint,
    Map<String, dynamic> body,
    Map<String, dynamic> ? query,
  ) async {
    try {
      final response = await _dio.post(endpoint, data: body, queryParameters: query);
      if (kDebugMode) {
        print("Request Model : ${endpoint}-->${jsonEncode(body)}");
        print("Response Body : ${jsonEncode(response.data)}");
      }
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }catch(e){
      throw Exception("Something went wrong. Please try again.");
    }
  }

  /// Like [postRequest], but when the server answers 400/500 with a JSON body
  /// (e.g. `{ "success": false, "message": "..." }`) that body is returned
  /// instead of thrown, so the caller can show the server's message.
  Future<dynamic> postRequestKeepErrorBody(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.post(endpoint, data: body);
      if (kDebugMode) {
        print("Request Model : ${endpoint}-->${jsonEncode(body)}");
        print("Response Body : ${jsonEncode(response.data)}");
      }
      return response.data;
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.type == DioExceptionType.badResponse &&
          e.response?.statusCode != 401 &&
          data is Map<String, dynamic>) {
        if (kDebugMode) {
          print("Error Body [${e.response?.statusCode}] : ${jsonEncode(data)}");
        }
        return data;
      }
      throw _handleDioError(e);
    } catch (e) {
      throw Exception("Something went wrong. Please try again.");
    }
  }

  // ─────────────────────────────────────────────
  // PUT
  // ─────────────────────────────────────────────
  Future<dynamic> putRequest(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.put(endpoint, data: body);
      if (kDebugMode) {
        print("Request Model : ${endpoint}--> ${jsonEncode(body)}");
        print("Response Body : ${jsonEncode(response.data)}");
      }
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ─────────────────────────────────────────────
  // MULTIPART (Images)
  // ─────────────────────────────────────────────
  Future<dynamic> postRequestWithImages(
    String endpoint,
    Map<String, dynamic> data,
    List<Map<String, dynamic>>? images,
  ) async {
    try {
      final formData = FormData.fromMap(data);

      if (images != null) {
        for (final img in images) {
          final File file = img['file'];
          final String key = img['key'];

          formData.files.add(
            MapEntry(
              key,
              await MultipartFile.fromFile(
                file.path,
                filename: file.path.split('/').last,
              ),
            ),
          );
        }
      }

      final response = await _dio.post(endpoint, data: formData);
      if (kDebugMode) {
        print("Request Model : ${endpoint}--> fields: ${formData.fields}, files: ${formData.files.map((f) => f.key).toList()}");
        print("Response Body : ${jsonEncode(response.data)}");
      }
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ─────────────────────────────────────────────
  // ERROR HANDLER
  // ─────────────────────────────────────────────
  Exception _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception("Request timed out");
    }

    if (e.type == DioExceptionType.badResponse) {
      final status = e.response?.statusCode ?? 0;
      final data = e.response?.data;
      return Exception("Server error [$status]: $data");
    }

    if (e.type == DioExceptionType.connectionError) {
      return Exception("Network connection failed");
    }

    return Exception("Something went wrong. Please try again.");
  }
}
