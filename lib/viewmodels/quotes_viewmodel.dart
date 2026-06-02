// ============================================================
// ARCHIVO: lib/viewmodels/quotes_view_model.dart (VERSIÓN SIMPLIFICADA)
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote_model.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';

class QuotesViewModel extends ChangeNotifier {
  final ApiService _api = ApiService();
  static const String _quotesCacheKey = 'quotes_cache';
  
  List<Quote> quotes = [];
  bool isLoading = false;
  bool isOffline = false;
  String errorMessage = '';

  Future<void> loadQuotes() async {
    isLoading = true;
    errorMessage = '';
    isOffline = false;
    notifyListeners();

    try {
      final hasInternet = await ConnectivityService.isConnected();
      
      if (hasInternet) {
        // Online: intentar cargar desde API
        try {
          quotes = await _api.fetchQuotes();
          if (quotes.isNotEmpty) {
            // Guardar en caché
            final prefs = await SharedPreferences.getInstance();
            final jsonList = quotes.map((q) => q.toJson()).toList();
            await prefs.setString(_quotesCacheKey, jsonEncode(jsonList));
            debugPrint('✅ Frases actualizadas y guardadas en caché');
          }
        } catch (e) {
          debugPrint('Error online: $e');
          // Si falla online, intentar cargar caché
          await _loadFromCache();
          if (quotes.isNotEmpty) {
            errorMessage = 'Usando datos en caché (error de conexión)';
            isOffline = true;
          } else {
            errorMessage = 'No se pudieron cargar las frases';
          }
        }
      } else {
        // Offline: solo caché
        await _loadFromCache();
        if (quotes.isEmpty) {
          errorMessage = 'Sin conexión y sin datos guardados';
        } else {
          isOffline = true;
          debugPrint('📱 Modo offline - ${quotes.length} frases del caché');
        }
      }
    } catch (e) {
      errorMessage = 'Error al cargar frases';
      debugPrint('Error general: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_quotesCacheKey);
      if (jsonString != null) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        quotes = decoded.map((json) => Quote.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error cargando caché: $e');
      quotes = [];
    }
  }

  Future<void> refreshQuotes() async {
    final hasInternet = await ConnectivityService.isConnected();
    if (!hasInternet) {
      errorMessage = 'No hay conexión para actualizar';
      notifyListeners();
      return;
    }
    await loadQuotes();
  }

  String getStatusMessage() {
    if (isLoading) return 'Cargando...';
    if (errorMessage.isNotEmpty) return errorMessage;
    if (isOffline) return '📱 Modo offline';
    return '🌐 ${quotes.length} frases disponibles';
  }
}