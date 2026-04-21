import 'package:dio/dio.dart';

import 'api_client.dart';

/// 講客廣播 API client.
class RadioApiClient {
  RadioApiClient()
      : _dio = createBaseDio(
          baseUrl: 'https://api.hakkaradio.org.tw',
        );

  final Dio _dio;

  Dio get dio => _dio;
}
