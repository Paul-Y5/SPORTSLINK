import 'package:flutter/material.dart';
import 'package:sports_link/models/conquista.dart';

import 'package:sports_link/services/gamification_service.dart';

// ... (keep Conquista class or import it if separate, it's imported from models)

class PaginaConquistas extends StatefulWidget {
  final List<Conquista> conquistas; // Optional: pre-loaded achievements

  const PaginaConquistas({super.key, this.conquistas = const []});

  @override
  State<PaginaConquistas> createState() => _PaginaConquistasState();
}

class _PaginaConquistasState extends State<PaginaConquistas> {
  final GamificationService _gamificationService = GamificationService();
  late Future<List<Conquista>> _conquistasFuture;

  @override
  void initState() {
    super.initState();
    if (widget.conquistas.isNotEmpty) {
      _conquistasFuture = Future.value(widget.conquistas);
    } else {
      _conquistasFuture = _gamificationService.getAchievements();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conquistas'),
        backgroundColor: Colors.orange,
      ),
      body: FutureBuilder<List<Conquista>>(
        future: _conquistasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
             // Fallback for demo or error handling
             return Center(
               child: Text('Erro ao carregar conquistas: ${snapshot.error}'),
             );
          }

          final conquistas = snapshot.data ?? [];
          
          if (conquistas.isEmpty) {
            return const Center(
              child: Text(
                'Nenhuma conquista disponível no momento.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 3 / 4,
              ),
              itemCount: conquistas.length,
              itemBuilder: (context, index) {
                final conquista = conquistas[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: conquista.desbloqueada ? Colors.green[50] : Colors.grey[200],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          conquista.desbloqueada ? Icons.emoji_events : Icons.lock,
                          size: 48,
                          color: conquista.desbloqueada ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          conquista.nome,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: conquista.desbloqueada ? Colors.green : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(
                            conquista.descricao,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          conquista.desbloqueada ? 'Desbloqueada' : 'Bloqueada',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: conquista.desbloqueada ? Colors.green : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
