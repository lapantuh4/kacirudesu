

import '../config/api_config.dart';

String? resolveProductImageUrl(String? rawUrl) {
  if (rawUrl == null || rawUrl.trim().isEmpty) {
    return null;
  }

  final uri = Uri.tryParse(rawUrl.trim());

  if (uri == null) return null;

  final baseUri = Uri.parse(ApiConfig.baseUrl);

  if (uri.hasScheme) {
    final isLocalhost = uri.host == '127.0.0.1' ||
        uri.host == 'localhost' ||
        uri.host == '10.0.2.2';

    if (isLocalhost) {
      return baseUri
          .resolveUri(
            Uri(
              path: uri.path,
              query: uri.hasQuery ? uri.query : null,
            ),
          )
          .toString();
    }

    return uri.toString();
  }

  return baseUri.resolveUri(uri).toString();
}
