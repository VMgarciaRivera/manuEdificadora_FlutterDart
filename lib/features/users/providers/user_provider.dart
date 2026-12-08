import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/create_user_request.dart';
import '../models/update_user_request.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserProvider extends ChangeNotifier {
  UserProvider(this._userService);

  final UserService _userService;

  List<UserModel> _users = [];
  UserModel? _selectedUser;
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<UserModel> get users => List.unmodifiable(_users);
  UserModel? get selectedUser => _selectedUser;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _userService.getAll();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar los usuarios.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel?> fetchUserById(String id) async {
    _isLoadingDetail = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _userService.getById(id);
      _selectedUser = user;
      _upsertInList(user);
      return user;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo cargar el detalle del usuario.';
      return null;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<UserModel?> createUser(CreateUserRequest request) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _userService.create(request);
      _upsertInList(created);
      return created;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo crear el usuario.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<UserModel?> updateUser(String id, UpdateUserRequest request) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _userService.update(id, request);
      _selectedUser = updated;
      _upsertInList(updated);
      return updated;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo actualizar el usuario.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteUser(String id) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _userService.delete(id);
      _users.removeWhere((u) => u.id == id);
      if (_selectedUser?.id == id) {
        _selectedUser = null;
      }
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo eliminar el usuario.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clear() {
    _users = [];
    _selectedUser = null;
    _errorMessage = null;
    _isLoading = false;
    _isLoadingDetail = false;
    _isSubmitting = false;
    notifyListeners();
  }

  void _upsertInList(UserModel user) {
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index >= 0) {
      _users[index] = user;
    } else {
      _users.add(user);
    }
    _users.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
}
