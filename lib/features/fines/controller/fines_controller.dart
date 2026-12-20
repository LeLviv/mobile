import 'package:flutter/foundation.dart';

import '../../../core/payment/payment_polling.dart';
import '../data/fines_repository.dart';
import '../models/fine.dart';
import '../models/fine_payment_result.dart';

class FinesController extends ChangeNotifier {
  static const _fallbackErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const _invalidFineNumberMessage = 'Некоректний номер постанови/штрафу';

  final FinesRepository _repository;
  bool _disposed = false;

  FinesController(this._repository);

  List<Fine> _fines = const [];
  Fine? _lookedUpFine;
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isVerifyingPayment = false;
  String? _errorMessage;

  List<Fine> get fines => List.unmodifiable(_fines);
  Fine? get lookedUpFine => _lookedUpFine;
  bool get isLoading => _isLoading;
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

  void clearLookedUpFine() {
    if (_lookedUpFine == null) return;
    _lookedUpFine = null;
    _safeNotify();
  }

  Future<void> loadMyFines({
    FineStatus? status,
    FineType? type,
    String? licensePlate,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      _fines = await _repository.getMyFines(
        status: status,
        type: type,
        licensePlate: licensePlate,
      );
    } on FinesException catch (e) {
      _errorMessage = e.message;
    } catch (e, st) {
      debugPrint('FinesController.loadMyFines failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<Fine?> lookupByNumber(String fineNumber) async {
    if (_isSubmitting) return null;

    final trimmed = fineNumber.trim();
    if (trimmed.isEmpty) {
      _errorMessage = _invalidFineNumberMessage;
      _safeNotify();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _lookedUpFine = null;
    _safeNotify();

    try {
      final found = await _repository.lookupFineByNumber(trimmed);
      _lookedUpFine = found;
      return found;
    } on FinesException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('FinesController.lookupByNumber failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<FinePaymentResult?> payFine(String fineId) async {
    if (_isSubmitting) return null;

    _isSubmitting = true;
    _errorMessage = null;
    _safeNotify();

    try {
      return await _repository.payFine(fineId);
    } on FinesException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('FinesController.payFine failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<Fine?> pollFineStatus(String fineId) async {
    if (_isVerifyingPayment) return null;

    _isVerifyingPayment = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final updated = await pollUntil<Fine>(
        fetcher: () => _repository.getFineById(fineId),
        isComplete: (fine) => fine.status == FineStatus.paid,
      );

      if (_disposed) return updated;

      if (updated != null) {
        _replaceFineLocally(updated);
      }

      return updated;
    } on FinesException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('FinesController.pollFineStatus failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isVerifyingPayment = false;
      _safeNotify();
    }
  }

  void _replaceFineLocally(Fine updated) {
    final index = _fines.indexWhere((f) => f.id == updated.id);
    if (index != -1) {
      final next = List<Fine>.from(_fines);
      next[index] = updated;
      _fines = next;
    }

    if (_lookedUpFine?.id == updated.id) {
      _lookedUpFine = updated;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    super.dispose();
  }
}
