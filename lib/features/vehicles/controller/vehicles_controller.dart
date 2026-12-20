import 'package:flutter/foundation.dart';

import '../data/vehicles_repository.dart';
import '../models/vehicle.dart';

class VehiclesController extends ChangeNotifier {
  static const _fallbackErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const _invalidPlateMessage =
      'Некоректний номер авто або досягнуто ліміт (макс. 10 авто)';

  final VehiclesRepository _repository;
  bool _disposed = false;

  VehiclesController(this._repository);

  List<Vehicle> _vehicles = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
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

  Future<void> loadVehicles() async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      _vehicles = await _repository.getVehicles();
    } on VehiclesException catch (e) {
      _errorMessage = e.message;
    } catch (e, st) {
      debugPrint('VehiclesController.loadVehicles failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<Vehicle?> addVehicle(String licensePlate, [String? label]) async {
    if (_isSubmitting) return null;

    if (licensePlate.trim().isEmpty) {
      _errorMessage = _invalidPlateMessage;
      _safeNotify();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final created = await _repository.addVehicle(
        licensePlate: licensePlate,
        label: label,
      );
      _vehicles = [..._vehicles, created];
      return created;
    } on VehiclesException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e, st) {
      debugPrint('VehiclesController.addVehicle failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return null;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<bool> deleteVehicle(String id) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _errorMessage = null;
    _safeNotify();

    try {
      await _repository.deleteVehicle(id);
      _vehicles = _vehicles.where((v) => v.id != id).toList();
      return true;
    } on VehiclesException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e, st) {
      debugPrint('VehiclesController.deleteVehicle failed: $e\n$st');
      _errorMessage = _fallbackErrorMessage;
      return false;
    } finally {
      _isSubmitting = false;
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
