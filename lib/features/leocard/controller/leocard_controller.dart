import 'package:flutter/foundation.dart';

import '../../../core/payment/payment_polling.dart';
import '../data/leocard_repository.dart';
import '../models/leocard.dart';
import '../models/leocard_topup_result.dart';

class LeocardController extends ChangeNotifier {
  static const _fallbackErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const _invalidCardNumberMessage =
      'Номер картки має містити 8–19 цифр або досягнуто ліміт (макс. 5 карток)';
  static const _invalidTopupAmountMessage =
      'Сума поповнення має бути від 1 до 10 000 грн';

  static const int minTopupKopiyok = 100;
  static const int maxTopupKopiyok = 1000000;

  final LeocardRepository _repository;
  bool _disposed = false;

  LeocardController(this._repository);

  List<Leocard> _cards = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isVerifyingPayment = false;
  String? _errorMessage;

  List<Leocard> get cards => List.unmodifiable(_cards);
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

  Future<void> loadCards() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      _cards = await _repository.getCards();
    } on LeocardException catch (e) {
      _errorMessage = e.message;
    } catch (e, st) {
      debugPrint('LeocardController.loadCards failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<Leocard?> addCard(String cardNumber, [String? label]) async {
    if (_isSubmitting) return null;

    if (cardNumber.trim().isEmpty) {
      _errorMessage = _invalidCardNumberMessage;
      _safeNotify();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final created = await _repository.addCard(
        cardNumber: cardNumber,
        label: label,
      );
      _cards = [..._cards, created];
      return created;
    } on LeocardException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('LeocardController.addCard failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<bool> deleteCard(String cardId) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _errorMessage = null;
    _safeNotify();

    try {
      await _repository.deleteCard(cardId);
      _cards = _cards.where((c) => c.id != cardId).toList();
      return true;
    } on LeocardException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e, st) {
      debugPrint('LeocardController.deleteCard failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<LeocardTopupResult?> initiateTopup(
    String cardId,
    int amountKopiyok,
  ) async {
    if (_isSubmitting) return null;

    if (amountKopiyok < minTopupKopiyok || amountKopiyok > maxTopupKopiyok) {
      _errorMessage = _invalidTopupAmountMessage;
      _safeNotify();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _safeNotify();

    try {
      return await _repository.createTopup(
        cardId: cardId,
        amountKopiyok: amountKopiyok,
      );
    } on LeocardException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('LeocardController.initiateTopup failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<bool> pollBalanceAfterTopup(
    String cardId,
    int previousBalanceKopiyok,
  ) async {
    if (_isVerifyingPayment) return false;

    _isVerifyingPayment = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final updatedCards = await pollUntil<List<Leocard>>(
        fetcher: () async {
          if (_disposed) return _cards;
          return _repository.getCards();
        },
        isComplete: (cards) =>
            _disposed ||
            cards.any(
              (c) =>
                  c.id == cardId && c.balanceKopiyok > previousBalanceKopiyok,
            ),
      );

      if (_disposed || updatedCards == null) {
        return false;
      }

      _cards = updatedCards;
      return updatedCards.any(
        (c) => c.id == cardId && c.balanceKopiyok > previousBalanceKopiyok,
      );
    } finally {
      _isVerifyingPayment = false;
      _safeNotify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    super.dispose();
  }
}
