import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/market/market_board.dart';
import 'package:trading_cafe_revision/data/market_board_source.dart';

/// What the dashboard shows: the last board received, which stays on screen
/// while refreshing and when the network is down.
@immutable
class DashboardState {
  const new({
    required this.hasToken,
    this.board,
    this.isRefreshing = false,
    this.problem,
  });

  final bool hasToken;
  final MarketBoard? board;
  final bool isRefreshing;

  /// Why the last refresh failed.
  final DashboardProblem? problem;
}

enum DashboardProblem {
  offline('Pas de connexion : voici les dernières données reçues.'),
  tokenRejected(
    'GitHub refuse ce jeton : il a peut-être expiré. Remplace-le avec '
    'l’icône clé.',
  ),
  notFound(
    'Fichier introuvable. Vérifie que le jeton donne accès à fpa-toolkit, et '
    'que la pull request du tableau de bord y est fusionnée.',
  ),
  unreadable('Le fichier reçu est illisible.'),
  appTooOld('Les données ont changé de format : mets l’appli à jour.'),
  unexpected('GitHub ne répond pas normalement. Réessaie plus tard.');

  new(this.message);

  final String message;
}

final AsyncNotifierProvider<DashboardNotifier, DashboardState>
dashboardProvider =
    AsyncNotifierProvider.autoDispose<DashboardNotifier, DashboardState>(
      DashboardNotifier.new,
    );

class DashboardNotifier extends AsyncNotifier<DashboardState> {
  @override
  Future<DashboardState> build() async {
    final saved = await ref.watch(boardStoreProvider).read();
    final token = await ref.watch(tokenStoreProvider).read();
    return DashboardState(
      hasToken: token != null,
      board: switch (saved == null ? null : readMarketBoard(saved)) {
        BoardRead(:final board) => board,
        _ => null,
      },
    );
  }

  /// Downloads the file; a failure keeps the board already shown.
  Future<void> refresh() async {
    final current = await future;
    if (current.isRefreshing || !ref.mounted) return;
    state = AsyncData(
      DashboardState(
        hasToken: current.hasToken,
        board: current.board,
        isRefreshing: true,
      ),
    );
    final token = await ref.read(tokenStoreProvider).read();
    if (!ref.mounted) return;
    final download = await ref
        .read(marketBoardSourceProvider)
        .download(token: token);
    if (!ref.mounted) return;
    final (board, problem) = switch (download) {
      DownloadFailed(:final reason) => (null, _problemOf(reason)),
      Downloaded(:final text) => switch (readMarketBoard(text)) {
        BoardRead(:final board) => (board, null),
        BoardUnreadable(needsAppUpdate: true) => (
          null,
          DashboardProblem.appTooOld,
        ),
        BoardUnreadable() => (null, DashboardProblem.unreadable),
      },
    };
    if (board != null && download is Downloaded) {
      await ref.read(boardStoreProvider).write(download.text);
      if (!ref.mounted) return;
    }
    state = AsyncData(
      DashboardState(
        hasToken: token != null,
        board: board ?? current.board,
        problem: problem,
      ),
    );
  }

  Future<void> saveToken(String token) async {
    await ref.read(tokenStoreProvider).write(token.trim());
    await refresh();
  }

  static DashboardProblem _problemOf(DownloadFailure reason) =>
      switch (reason) {
        DownloadFailure.offline => DashboardProblem.offline,
        DownloadFailure.tokenRejected => DashboardProblem.tokenRejected,
        DownloadFailure.notFound => DashboardProblem.notFound,
        DownloadFailure.unexpected => DashboardProblem.unexpected,
      };
}
