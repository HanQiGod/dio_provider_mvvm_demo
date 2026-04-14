import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'mock_server.dart';

class MockServerAdapter implements HttpClientAdapter {
  MockServerAdapter(this._mockServer);

  final MockServer _mockServer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final result = await _mockServer.handle(options);
    return ResponseBody.fromString(
      jsonEncode(result.body),
      result.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
