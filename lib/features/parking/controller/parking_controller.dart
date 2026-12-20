import 'package:flutter/foundation.dart';

import '../../../core/payment/payment_polling.dart';
import '../data/parking_repository.dart';
import '../models/parking_lot.dart';
import '../models/parking_payment_result.dart';
import '../models/parking_session.dart';

class ParkingController extends ChangeNotifier {
  static const _fallbackErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const _invalidDurationMessage =
      'Тривалість має бути від 15 хв до 24 год';

  static const int minDurationMinutes = 15;
  static const int maxDurationMinutes = 1440;

  final ParkingRepository _repository;
  bool _disposed = false;

  ParkingController(this._repository);

  List<ParkingLot> _lots = const [];
  List<ParkingSession> _activeSessions = const [];
  List<ParkingSession> _historySessions = const [];
  bool _isLoadingLots = false;
  int _sessionLoadCount = 0;
  bool _isSubmitting = false;
  bool _isVerifyingPayment = false;
  String? _errorMessage;

  List<ParkingLot> get lots => List.unmodifiable(_lots);
  List<ParkingSession> get activeSessions => List.unmodifiable(_activeSessions);
  List<ParkingSession> get historySessions =>
      List.unmodifiable(_historySessions);
  bool get isLoadingLots => _isLoadingLots;
  bool get isLoadingSessions => _sessionLoadCount > 0;
  bool get isSubmitting => _isSubmitting;
  bool get isVerifyingPayment => _isVerifyingPayment;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  ParkingSession? activeSessionForVehicle(String vehicleId) {
    for (final session in _activeSessions) {
      if (session.vehicleId == vehicleId && session.isEffectivelyActive) {
        return session;
      }
    }
    return null;
  }

  int calculatePreviewKopiyok(int hourlyRateKopiyok, int durationMinutes) =>
      (hourlyRateKopiyok * durationMinutes / 60).round();

  Future<void> loadLots({String? search}) async {
    _isLoadingLots = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final fetched = await _repository.getLots(search: search);
      if (_disposed) return;
      _lots = fetched;
    } on ParkingException catch (e) {
      _errorMessage = e.message;
    } catch (e, st) {
      debugPrint('ParkingController.loadLots failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
    } finally {
      _isLoadingLots = false;
      _safeNotify();
    }
  }

  Future<void> loadActiveSessions({String? vehicleId}) async {
    _sessionLoadCount++;
    _errorMessage = null;
    _safeNotify();

    try {
      final fetched = await _repository.getActiveSessions(vehicleId: vehicleId);
      if (_disposed) return;
      _activeSessions = fetched;
    } on ParkingException catch (e) {
      _errorMessage = e.message;
    } catch (e, st) {
      debugPrint('ParkingController.loadActiveSessions failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
    } finally {
      _sessionLoadCount--;
      _safeNotify();
    }
  }

  Future<void> loadHistory() async {
    _sessionLoadCount++;
    _errorMessage = null;
    _safeNotify();

    try {
      final fetched = await _repository.getHistory();
      if (_disposed) return;
      _historySessions = fetched;
    } on ParkingException catch (e) {
      _errorMessage = e.message;
    } catch (e, st) {
      debugPrint('ParkingController.loadHistory failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
    } finally {
      _sessionLoadCount--;
      _safeNotify();
    }
  }

  Future<ParkingPaymentResult?> startParking({
    required String vehicleId,
    required int parkingLotId,
    required int durationMinutes,
  }) async {
    if (_isSubmitting) return null;

    if (durationMinutes < minDurationMinutes ||
        durationMinutes > maxDurationMinutes) {
      _errorMessage = _invalidDurationMessage;
      _safeNotify();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _safeNotify();

    try {
      return await _repository.startSession(
        vehicleId: vehicleId,
        parkingLotId: parkingLotId,
        durationMinutes: durationMinutes,
      );
    } on ParkingException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('ParkingController.startParking failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<ParkingPaymentResult?> extendParking({
    required String sessionId,
    required int additionalMinutes,
  }) async {
    if (_isSubmitting) return null;

    if (additionalMinutes < minDurationMinutes ||
        additionalMinutes > maxDurationMinutes) {
      _errorMessage = _invalidDurationMessage;
      _safeNotify();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _safeNotify();

    try {
      return await _repository.extendSession(
        sessionId: sessionId,
        additionalMinutes: additionalMinutes,
      );
    } on ParkingException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('ParkingController.extendParking failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<ParkingSession?> pollSessionActive(String sessionId) async {
    if (_isVerifyingPayment) return null;

    _isVerifyingPayment = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final updated = await pollUntil<ParkingSession?>(
        fetcher: () async {
          if (_disposed) return null;
          return _repository.getSessionById(sessionId);
        },
        isComplete: (session) =>
            _disposed ||
            (session != null && session.status == ParkingSessionStatus.active),
      );

      if (_disposed) return updated;

      if (updated != null && updated.status == ParkingSessionStatus.active) {
        await _refreshActiveSessionsSilently(fallbackSession: updated);
      }

      return updated;
    } on ParkingException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('ParkingController.pollSessionActive failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isVerifyingPayment = false;
      _safeNotify();
    }
  }

  Future<ParkingSession?> pollSessionExtended(
    String sessionId,
    DateTime previousEndTime,
  ) async {
    if (_isVerifyingPayment) return null;

    _isVerifyingPayment = true;
    _errorMessage = null;
    _safeNotify();

    final previousUtc = previousEndTime.toUtc();

    try {
      final updated = await pollUntil<ParkingSession?>(
        fetcher: () async {
          if (_disposed) return null;
          return _repository.getSessionById(sessionId);
        },
        isComplete: (session) =>
            _disposed ||
            (session != null &&
                session.endTime != null &&
                session.endTime!.toUtc().isAfter(previousUtc)),
      );

      if (_disposed) return updated;

      if (updated != null &&
          updated.endTime != null &&
          updated.endTime!.toUtc().isAfter(previousUtc)) {
        await _refreshActiveSessionsSilently(fallbackSession: updated);
      }

      return updated;
    } on ParkingException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('ParkingController.pollSessionExtended failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isVerifyingPayment = false;
      _safeNotify();
    }
  }

  Future<void> _refreshActiveSessionsSilently({
    ParkingSession? fallbackSession,
  }) async {
    try {
      final refreshed = await _repository.getActiveSessions();
      if (_disposed) return;
      _activeSessions = refreshed;
    } catch (e, st) {
      debugPrint(
        'ParkingController._refreshActiveSessionsSilently failed: $e\n$st',
      );
      if (!_disposed && fallbackSession != null) {
        _upsertActiveSessionLocally(fallbackSession);
      }
    }
  }

  void _upsertActiveSessionLocally(ParkingSession updated) {
    final index = _activeSessions.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      final next = List<ParkingSession>.from(_activeSessions);
      next[index] = updated;
      _activeSessions = next;
    } else {
      _activeSessions = [updated, ..._activeSessions];
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    super.dispose();
  }
}
