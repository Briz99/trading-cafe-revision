import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';

/// Where the dashboard file comes from.
abstract interface class MarketBoardSource {
  /// Never throws: every failure is a [DownloadFailed].
  Future<DownloadResult> download({required String? token});
}

@immutable
sealed class DownloadResult {
  const new();
}

final class Downloaded extends DownloadResult {
  const new(this.text);

  final String text;
}

final class DownloadFailed extends DownloadResult {
  const new(this.reason);

  final DownloadFailure reason;
}

enum DownloadFailure {
  /// No network, or no answer in time.
  offline,

  /// GitHub does not know this token, or it has expired.
  tokenRejected,

  /// The token cannot see the file, or the file is not on `main` yet.
  /// GitHub answers the same in both cases.
  notFound,

  /// Anything else GitHub answered.
  unexpected,
}

/// Reads the file on fpa-toolkit's `main` branch through GitHub's API.
class GitHubMarketBoardSource implements MarketBoardSource {
  new({http.Client? client}) : _client = client ?? http.Client();

  static final Uri fileUri = Uri.https(
    'api.github.com',
    '/repos/Briz99/fpa-toolkit/contents/data/tableau_de_bord.json',
    {'ref': 'main'},
  );

  final http.Client _client;

  @override
  Future<DownloadResult> download({required String? token}) async {
    final http.Response response;
    try {
      response = await _client
          .get(
            fileUri,
            headers: {
              'Accept': 'application/vnd.github.raw+json',
              'X-GitHub-Api-Version': '2022-11-28',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      return const DownloadFailed(DownloadFailure.offline);
    } on http.ClientException {
      return const DownloadFailed(DownloadFailure.offline);
    } on IOException {
      return const DownloadFailed(DownloadFailure.offline);
    }
    return switch (response.statusCode) {
      200 => Downloaded(utf8.decode(response.bodyBytes, allowMalformed: true)),
      401 => const DownloadFailed(DownloadFailure.tokenRejected),
      404 => const DownloadFailed(DownloadFailure.notFound),
      _ => const DownloadFailed(DownloadFailure.unexpected),
    };
  }
}
