import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_auth_service.dart';

// Mi controlador
class AuthController extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  bool _isLoading = false;
  String _errorMessage = '';

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  set errorMessage(String value) {
    _errorMessage = value;
    notifyListeners();
  }

  // Lógica de Inicio de Sesión
  Future<bool> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      _errorMessage = 'Por favor, llena todos los campos.';
      notifyListeners();
      return false;
    }

    if (!email.endsWith('@correo.unimet.edu.ve')) {
      _errorMessage = 'Acceso restringido. Usa tu correo institucional.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await _authService.auth.signInWithEmailAndPassword(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Credenciales inválidas o error de conexión.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> registrarUsuario(String nombre, String email, String password, String tipoUsuario) async {
    if (nombre.isEmpty || email.isEmpty || password.isEmpty) {
      _errorMessage = 'Por favor, llena todos los campos.';
      notifyListeners();
      return false;
    }

    if (!email.endsWith('@correo.unimet.edu.ve')) {
      _errorMessage = 'Registro restringido. Usa tu correo institucional.';
      notifyListeners();
      return false;
    }

    if (password.length < 6) {
      _errorMessage = 'La contraseña debe tener al menos 6 caracteres.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      UserCredential userCredential = await _authService.auth
          .createUserWithEmailAndPassword(email: email, password: password);

      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(userCredential.user!.uid)
          .set({
        'nombre_completo': nombre,
        'correo_institucional': email,
        'tipo_usuario': tipoUsuario,
        'rol': tipoUsuario == 'Prestador de Servicio' ? 'Prestador de Servicio' : 'Viajero',
        'estado_cuenta': 'Activo',
      });

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al registrar el usuario o correo ya en uso.';
      notifyListeners();
      return false;
    }
  }
}