import 'dart:io' show SocketException;
import 'dart:typed_data' show Uint8List;

import 'package:http/http.dart';
import 'package:flutter_template/core/functions/enum_helper.dart';

enum RequestProtocols {
  http,
  https,
}

enum RequestMethods {
  get,
  post,
}

String _getPathUrl(String path) {
  String _path = path.startsWith('/') ? path : '/$path';
  // if (_path.endsWith('/')) _path = _path.substring(0, _path.length - 1);

  return _path;
}

String _getBodyUrl(Map<String, dynamic> body) {
  var _bodyUrl = '';
  body.forEach((key, value) => _bodyUrl += '$key=$value&');

  return _bodyUrl.substring(0, _bodyUrl.length - 1);
}

String _getRequestUrl({
  required RequestProtocols requestProtocol,
  required String domain,
  String? path,
  Map<String, dynamic>? body,
}) {
  final _path = path == null ? '' : _getPathUrl(path);
  final _requestProtocol = getEnumRawValue(requestProtocol);

  return body == null
      ? '$_requestProtocol://$domain$_path'
      : '$_requestProtocol://$domain$_path?${_getBodyUrl(body)}';
}

class HttpHelper {
  static const String RESPONSE_MESSAGE_TIMEOUT = 'Timeout';
  static const String RESPONSE_HEADER_CONTENT_TYPE = 'content-type';
  static const String CONTENT_TYPE_HTML = 'text/html';
  static const String REQUEST_METHOD_POST = 'POST';

  static final HttpHelper shared = HttpHelper();

  Future<Response> makeGetRequest({
    required RequestProtocols requestProtocol,
    required String domain,
    String? path,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
  }) async {
    final String _url = _getRequestUrl(
      requestProtocol: requestProtocol,
      domain: domain,
      path: path,
      body: body,
    );
    try {
      final Response _response = await get(Uri.parse(_url), headers: headers);

      return _response;
    } on SocketException {
      return Response(
        RESPONSE_MESSAGE_TIMEOUT,
        500,
        headers: {RESPONSE_HEADER_CONTENT_TYPE: CONTENT_TYPE_HTML},
      );
    }
  }

  Future<Response> makePostRequest({
    required RequestProtocols requestProtocol,
    required String domain,
    String? path,
    Map<String, String>? headers,
    Object? body,
  }) async {
    final String _url = _getRequestUrl(
      requestProtocol: requestProtocol,
      domain: domain,
      path: path,
    );

    try {
      final Response _response = await post(
        Uri.parse(_url),
        headers: headers,
        body: body,
      );

      return _response;
    } on SocketException {
      return Response(
        RESPONSE_MESSAGE_TIMEOUT,
        500,
        headers: {RESPONSE_HEADER_CONTENT_TYPE: CONTENT_TYPE_HTML},
      );
    }
  }

  Future<Response> makePostRequestWithFiles({
    required RequestProtocols requestProtocol,
    required String domain,
    required Map<String, Uint8List> files,
    String? path,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
  }) async {
    final String _url = _getRequestUrl(
      requestProtocol: requestProtocol,
      domain: domain,
      path: path,
    );
    final MultipartRequest _request =
        MultipartRequest(REQUEST_METHOD_POST, Uri.parse(_url));

    _request.headers.addAll(headers ?? {});

    body?.forEach((key, value) => _request.fields[key] = value);

    files.forEach((key, value) =>
        _request.files.add(MultipartFile.fromBytes(key, value, filename: key)));

    final StreamedResponse _response = await _request.send();

    return Response.fromStream(_response);
  }
}
