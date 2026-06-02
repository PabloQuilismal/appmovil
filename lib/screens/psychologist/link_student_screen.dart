// ============================================================
// ARCHIVO: lib/screens/parent/link_student_screen.dart
// DESCRIPCIÓN: Pantalla del padre para vincular al estudiante
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LinkStudentScreen extends StatefulWidget {
  const LinkStudentScreen({super.key});

  @override
  State<LinkStudentScreen> createState() => _LinkStudentScreenState();
}

class _LinkStudentScreenState extends State<LinkStudentScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  String get _fullCode =>
      _controllers.map((c) => c.text).join();

  Future<void> _linkStudent() async {
    if (_fullCode.length < 6) {
      setState(() => _errorMessage = 'Ingresa los 6 dígitos del código.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw 'No hay sesión activa.';

      // Buscar el código en Firestore
      final codeDoc = await FirebaseFirestore.instance
          .collection('link_codes')
          .doc(_fullCode)
          .get();

      if (!codeDoc.exists) {
        setState(() => _errorMessage = 'Código incorrecto. Verifica con tu estudiante.');
        return;
      }

      final studentId = codeDoc.data()?['studentId'] as String?;
      if (studentId == null) {
        setState(() => _errorMessage = 'Código inválido. Pide uno nuevo al estudiante.');
        return;
      }

      // Verificar que no sea el mismo usuario
      if (studentId == user.uid) {
        setState(() => _errorMessage = 'No puedes vincularte a tu propia cuenta.');
        return;
      }

      // Vincular: guardar studentId en el perfil del padre
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'linkedStudentId': studentId});

      // También guardar parentId en el perfil del estudiante
      await FirebaseFirestore.instance
          .collection('users')
          .doc(studentId)
          .update({'linkedParentId': user.uid});

      if (!mounted) return;

      // Mostrar éxito y volver
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('¡Vinculación exitosa! Ya recibirás alertas del estudiante.'),
          backgroundColor: const Color(0xFF1D9E75),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 3),
        ),
      );

      Navigator.pop(context, true); // true = vinculación exitosa

    } catch (e) {
      setState(() => _errorMessage = 'Ocurrió un error. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF1A1040), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Vincular estudiante',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1040))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Ícono
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3DE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text('🔗', style: TextStyle(fontSize: 34)),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text('Ingresa el código',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1040))),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Pide a tu estudiante que abra su perfil\ny te comparta el código de 6 dígitos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF888780),
                    height: 1.5),
              ),
            ),

            const SizedBox(height: 32),

            // ---- CAMPOS DE 6 DÍGITOS ----
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (index) {
                return Container(
                  width: 48,
                  height: 58,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: TextField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1040),
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: const Color(0xFFF5F4F0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF7C5FE6), width: 2),
                      ),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 5) {
                        // Avanza al siguiente campo
                        _focusNodes[index + 1].requestFocus();
                      } else if (value.isEmpty && index > 0) {
                        // Retrocede al anterior
                        _focusNodes[index - 1].requestFocus();
                      }
                      // Intenta vincular automáticamente cuando completa
                      if (_fullCode.length == 6) {
                        _linkStudent();
                      }
                    },
                  ),
                );
              }),
            ),

            const SizedBox(height: 16),

            // Error
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEBEB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Color(0xFFA32D2D), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_errorMessage!,
                          style: const TextStyle(
                              color: Color(0xFFA32D2D), fontSize: 13)),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Botón vincular
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _linkStudent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C5FE6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Vincular estudiante',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500)),
              ),
            ),

            const SizedBox(height: 20),

            // Info de privacidad
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F4F0),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🔒', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tu privacidad es importante. No verás los mensajes del chat de tu estudiante, solo recibirás sugerencias generales de apoyo.',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF888780),
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}