import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../repositories/offline_queue_repo.dart';

class SyncManager {
  static final SyncManager instance = SyncManager._();
  SyncManager._();

  final _api = ApiService();
  final _queue = OfflineQueueRepo();
  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _timer;
  bool _running = false;

  Future<void> init() async {
    if (_running) return;
    _running = true;

    // Dengarkan perubahan konektivitas
    _sub = Connectivity().onConnectivityChanged.listen((_) => _kick());
    // Periodic retry (mis. setiap 20 detik)
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _kick());

    // Coba langsung saat startup
    unawaited(_kick());
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _timer?.cancel();
    _running = false;
  }

  Future<void> _kick() async {
    // Cek dulu apakah ada koneksi
    final conn = await Connectivity().checkConnectivity();
    final hasNet = conn.any((c) => c != ConnectivityResult.none);
    if (!hasNet) return;

    final items = await _queue.all();
    for (final row in items) {
      final id = row['id'] as int;
      final kind = row['kind'] as String;
      final payloadStr = row['payload'] as String;
      final payload = jsonDecode(payloadStr) as Map<String, dynamic>;

      try {
        if (kind == 'order.create') {
          await _api.createOrder(payload);
          await _queue.remove(id);
        } else {
          // Unknown kind -> buang saja agar antrian nggak macet
          await _queue.remove(id);
        }
      } catch (e) {
        // Simpan error + naikkan try_count; hentikan loop jika server masih down
        await _queue.markTried(id, error: e.toString());
        // Kalau error server (5xx) atau network, hentikan dulu — coba lagi nanti
        if (e is DioException) {
          final code = e.response?.statusCode ?? 0;
          final transient = code == 0 || code >= 500;
          if (transient) break;
        } else {
          break;
        }
      }
    }
  }
}
