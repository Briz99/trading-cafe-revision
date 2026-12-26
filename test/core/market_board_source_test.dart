import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trading_cafe_revision/data/market_board_source.dart';

void main() {
  Future<DownloadResult> answer(int status) => GitHubMarketBoardSource(
    client: MockClient((_) async => http.Response('', status)),
  ).download(token: 'jeton');

  test('asks GitHub for the raw file with the token', () async {
    late http.Request sent;
    final source = GitHubMarketBoardSource(
      client: MockClient((request) async {
        sent = request;
        return http.Response.bytes(utf8.encode('déclenché'), 200);
      }),
    );
    final result = await source.download(token: 'jeton');
    expect((result as Downloaded).text, 'déclenché');
    expect(sent.url.host, 'api.github.com');
    expect(sent.headers['Authorization'], 'Bearer jeton');
    expect(sent.url.toString(), isNot(contains('jeton')));
  });

  test('each refusal has its own reason', () async {
    for (final (status, reason) in [
      (401, DownloadFailure.tokenRejected),
      (404, DownloadFailure.notFound),
      (500, DownloadFailure.unexpected),
    ]) {
      expect((await answer(status) as DownloadFailed).reason, reason);
    }
  });

  test('no network is offline, not a crash', () async {
    final source = GitHubMarketBoardSource(
      client: MockClient((_) => throw http.ClientException('coupé')),
    );
    final result = await source.download(token: null);
    expect((result as DownloadFailed).reason, DownloadFailure.offline);
  });
}
