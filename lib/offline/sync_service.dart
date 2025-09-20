import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import 'outbox_repo.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  final s = SyncService(ApiService(), OutboxRepo());
  s.start();
  ref.onDispose(() => s.dispose());
  return s;
});

class SyncService {
  final ApiService api;
  final OutboxRepo outbox;
  StreamSubscription? _sub;
  Timer? _timer;

  SyncService(this.api, this.outbox);

  void start() {
    _sub = Connectivity().onConnectivityChanged.listen((_) => _kick());
    _timer = Timer.periodic(const Duration(seconds: 12), (_) => _kick());
    _kick();
  }

  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
  }

  Future<void> _kick() async {
    try {
      final ok = await api.health();
      if (ok['ok'] == true) {
        await _syncLoop();
      }
    } catch (_) {
// offline/server down — diam, nanti dicoba lagi
    }
  }

  Future<void> _syncLoop() async {
    var batch = await outbox.all(limit: 50);
    while (batch.isNotEmpty) {
      for (final it in batch) {
        final headers = {'Idempotency-Key': it.idempotencyKey};
        try {
          await api.rawRequest(
            method: it.method,
            path: it.endpoint,
            body: it.body,
            extraHeaders: headers,
          );
          await outbox.remove(it.id!);
        } catch (e) {
          await outbox.markTried(it.id!, error: e.toString());
          rethrow; // hentikan loop; nanti dicoba lagi oleh timer/conn change
        }
      }
      batch = await outbox.all(limit: 50);
    }
  }
}
