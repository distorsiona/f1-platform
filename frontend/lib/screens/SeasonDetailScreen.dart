import 'package:flutter/material.dart';

class SeasonDetailScreen extends StatelessWidget {
  final int year;

  const SeasonDetailScreen({
    super.key,
    required this.year,
  });

  static const colorGrisFondo = Color(0xFFEFEFEF);
  static const colorGrisTexto = Color(0xFF383838);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorGrisFondo,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Temporada $year',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: colorGrisTexto,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _placeholderCard(
                      title: 'Standings',
                      description:
                          'Aquí conectaremos la clasificación de pilotos y constructores.',
                    ),
                    const SizedBox(height: 18),
                    _placeholderCard(
                      title: 'Carreras',
                      description:
                          'Aquí aparecerán todas las carreras de la temporada y sus resultados.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.tonalIcon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.chevron_left),
          label: const Text(
            'Volver',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeholderCard({
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: colorGrisTexto,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: colorGrisTexto,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
