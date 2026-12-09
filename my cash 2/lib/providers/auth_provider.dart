import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/account_storage_service.dart';
import '../services/mock_data_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isRegistered = false;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;

  String? _registeredPhone;
  String? _registeredNid;
  String? _registeredPin;

  UserModel? get currentUser => _currentUser;
  bool get isRegistered => _isRegistered;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get registeredPhone => _registeredPhone;
  String? get registeredNid => _registeredNid;

  bool verifyPin(String pin) {
    final trimmed = pin.trim();
    if (trimmed.length != 5) return false;
    return _registeredPin == null || trimmed == _registeredPin;
  }

  AuthProvider() {
    _loadPersistedState();
  }

  Future<void> _loadPersistedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isRegistered = prefs.getBool('my_cash_registered') ?? false;
      _registeredPhone = prefs.getString('my_cash_phone') ?? '01712-345678';
      _registeredPin = prefs.getString('my_cash_pin') ?? '12345';
      _registeredNid = prefs.getString('my_cash_nid') ?? '8291049281';
      if (_isRegistered) {
        _currentUser = UserModel(
          id: 'usr_persisted',
          name: prefs.getString('my_cash_name') ?? 'Abidur Rahman',
          email: _registeredPhone ?? '01712-345678',
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    final cleanPhone = AccountStorageService.cleanBdPhone(phone);
    if (!AccountStorageService.isValidBdPhone(cleanPhone) || otp.length != 6) {
      _errorMessage = 'সঠিক ১১ সংখ্যার ফোন নম্বর ও ৬ সংখ্যার OTP দিন';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _registeredPhone = cleanPhone;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> verifyNidAndFace({
    required String nidNumber,
    required String dob,
    required String fullName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    if (nidNumber.length < 10) {
      _errorMessage = 'সঠিক ১০ বা ১৭ সংখ্যার NID নম্বর দিন';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _registeredNid = nidNumber;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> completeRegistration({
    required String fullName,
    required String pin,
    required String confirmPin,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    if (pin.length != 5 || pin != confirmPin) {
      _errorMessage = '৫-সংখ্যার পিন সঠিকভাবে উভয় ঘরে দিন';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _registeredPin = pin;
    _isRegistered = true;
    final cleanPhone = AccountStorageService.cleanBdPhone(_registeredPhone ?? '01712345678');
    _registeredPhone = cleanPhone;
    _currentUser = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: fullName.isEmpty ? 'Abidur Rahman' : fullName,
      email: cleanPhone,
    );
    _isAuthenticated = false;
    _isLoading = false;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('my_cash_registered', true);
      await prefs.setString('my_cash_phone', cleanPhone);
      await prefs.setString('my_cash_name', _currentUser!.name);
      await prefs.setString('my_cash_pin', pin);
      if (_registeredNid != null) await prefs.setString('my_cash_nid', _registeredNid!);
      await AccountStorageService.saveAccountToVault(
        SavedAccountInfo(
          phone: cleanPhone,
          name: _currentUser!.name,
          pin: pin,
          nid: _registeredNid ?? '8291049281',
        ),
      );
    } catch (_) {}

    notifyListeners();
    return true;
  }

  Future<void> resetRegistrationForTesting() async {
    _isRegistered = false;
    _isAuthenticated = false;
    _registeredPhone = null;
    _registeredNid = null;
    _registeredPin = null;
    _currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('my_cash_registered');
      await prefs.remove('my_cash_phone');
      await prefs.remove('my_cash_name');
      await prefs.remove('my_cash_pin');
      await prefs.remove('my_cash_nid');
    } catch (_) {}
    notifyListeners();
  }

  Future<bool> login(String phone, String pin) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    if (phone.trim().isEmpty || pin.trim().length < 5) {
      _errorMessage = 'সঠিক অ্যাকাউন্ট নম্বর ও ৫-সংখ্যার পিন দিন';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (_registeredPin != null && pin != _registeredPin) {
      _errorMessage = 'ভুল পিন দিয়েছেন! আবার চেষ্টা করুন';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _currentUser = UserModel(
      id: 'usr_001',
      name: _currentUser?.name ?? 'Your Name',
      email: phone,
    );
    _isAuthenticated = true;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> loginWithBiometrics() async {
    if (!_isRegistered && _registeredPin == null) {
      _errorMessage = 'প্রথমে NID ও OTP দিয়ে রেজিস্ট্রেশন সম্পন্ন করুন!';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = UserModel(
      id: 'usr_001',
      name: _currentUser?.name ?? 'Your Name',
      email: _registeredPhone ?? '01712-345678',
    );
    _isAuthenticated = true;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  void updateProfile({String? name}) async {
    if (name != null && name.isNotEmpty) {
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(name: name);
      } else {
        _currentUser = UserModel(
          id: 'usr_001',
          name: name,
          email: _registeredPhone ?? '01712-345678',
        );
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('my_cash_name', name);
        if (_registeredPhone != null && _registeredPin != null) {
          await AccountStorageService.saveAccountToVault(
            SavedAccountInfo(
              phone: _registeredPhone!,
              name: name,
              pin: _registeredPin!,
              nid: _registeredNid ?? '8291049281',
            ),
          );
        }
      } catch (_) {}
      notifyListeners();
    }
  }

  Future<void> switchAccount(SavedAccountInfo acc) async {
    final cleanPhone = AccountStorageService.cleanBdPhone(acc.phone);
    _registeredPhone = cleanPhone;
    _registeredPin = acc.pin;
    _registeredNid = acc.nid;
    _isRegistered = true;
    _isAuthenticated = true;
    _currentUser = UserModel(
      id: 'usr_$cleanPhone',
      name: acc.name,
      email: cleanPhone,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('my_cash_registered', true);
      await prefs.setString('my_cash_phone', cleanPhone);
      await prefs.setString('my_cash_name', acc.name);
      await prefs.setString('my_cash_pin', acc.pin);
      await prefs.setString('my_cash_nid', acc.nid);
    } catch (_) {}
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }
}
