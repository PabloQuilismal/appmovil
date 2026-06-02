import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/quotes_viewmodel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<QuotesViewModel>().loadQuotes());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QuotesViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFF0F1124),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1D3A),
        title: const Row(
          children: [
            Icon(Icons.favorite, color: Color(0xFF7B8CFF)),
            SizedBox(width: 8),
            Text('Bridge Mind',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          if (vm.isOffline)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Chip(
                label: Text('OFFLINE', style: TextStyle(fontSize: 10)),
                backgroundColor: Color(0xFFFF6B6B),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => context.read<QuotesViewModel>().loadQuotes(),
          ),
        ],
      ),
      body: _buildBody(vm),
    );
  }

  Widget _buildBody(QuotesViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF7B8CFF)),
            SizedBox(height: 16),
            Text('Cargando bienestar...', 
                style: TextStyle(color: Colors.white54)),
          ],
        ),
      );
    }

    if (vm.errorMessage.isNotEmpty && vm.quotes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.white30),
            const SizedBox(height: 16),
            Text(vm.errorMessage,
                style: const TextStyle(color: Colors.white54),
                textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (vm.isOffline)
          Container(
            width: double.infinity,
            color: const Color(0xFFFF6B6B).withOpacity(0.15),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: const Text(
              '📴 Mostrando datos guardados (modo offline)',
              style: TextStyle(color: Color(0xFFFF9999), fontSize: 12),
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vm.quotes.length,
            itemBuilder: (context, index) {
              final quote = vm.quotes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: const Color(0xFF1A1D3A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(
                      color: Color(0xFF2D3166), width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.format_quote,
                          color: Color(0xFF7B8CFF), size: 28),
                      const SizedBox(height: 8),
                      Text(
                        quote.text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '— ${quote.author}',
                        style: const TextStyle(
                          color: Color(0xFF7B8CFF),
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}