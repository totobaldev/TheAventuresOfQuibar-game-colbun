import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../providers/ar_card_provider.dart';

/// Drawer lateral con galería de tarjetas capturadas
class GalleryDrawer extends StatelessWidget {
  const GalleryDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.backgroundColor,
      child: Consumer<ARCardProvider>(
        builder: (context, provider, child) {
          final capturedCards = provider.capturedCards;
          final totalCards = provider.availableCards.length;
          final capturedCount = capturedCards.length;
          final progress = totalCards > 0 ? (capturedCount / totalCards) : 0.0;

          return Column(
            children: [
              // Header con estadísticas
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryYellow,
                      AppTheme.darkYellow,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.collections,
                          color: AppTheme.textDark,
                          size: 32,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Mi Colección',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildStatRow('Capturadas', '$capturedCount de $totalCards'),
                    const SizedBox(height: 8),
                    _buildProgressBar(progress),
                    const SizedBox(height: 16),
                    _buildStatRow(
                      'Progreso',
                      '${(progress * 100).toStringAsFixed(0)}%',
                    ),
                  ],
                ),
              ),

              // Lista de tarjetas capturadas
              Expanded(
                child: capturedCards.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.photo_library_outlined,
                              size: 80,
                              color: Colors.white.withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No hay tarjetas capturadas',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Detecta objetos para comenzar',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.3),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: capturedCards.length,
                        itemBuilder: (context, index) {
                          final card = capturedCards[index];
                          return Card(
                            color: const Color(0xFF16213E),
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.purple.shade700,
                                      Colors.deepPurple.shade900,
                                    ],
                                  ),
                                ),
                                child: Icon(
                                  _getCategoryIcon(card.category),
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                              title: Text(
                                card.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    card.category,
                                    style: TextStyle(
                                      color: Colors.purple.shade300,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatDate(card.capturedAt),
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.info_outline,
                                  color: Colors.white70,
                                ),
                                onPressed: () {
                                  _showCardDetail(context, card);
                                },
                              ),
                              onTap: () {
                                _showCardDetail(context, card);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(double progress) {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.purple.shade300,
                Colors.deepPurple.shade500,
              ],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'arqueología':
        return Icons.museum;
      case 'arte':
        return Icons.palette;
      case 'historia natural':
        return Icons.nature;
      case 'ciencia':
        return Icons.science;
      case 'tecnología':
        return Icons.computer;
      default:
        return Icons.auto_awesome;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Sin fecha';
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showCardDetail(BuildContext context, dynamic card) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF16213E),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.shade700,
                      Colors.deepPurple.shade900,
                    ],
                  ),
                ),
                child: Icon(
                  _getCategoryIcon(card.category),
                  color: Colors.white,
                  size: 60,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                card.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                card.category,
                style: TextStyle(
                  color: Colors.purple.shade300,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                card.description,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
