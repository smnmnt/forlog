import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/orchid.dart';
import '../../widgets/orchid_illustration.dart';

class OrchidDetailsPage extends StatelessWidget {
  const OrchidDetailsPage({super.key, required this.orchid});

  final Orchid orchid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: const Text('Карточка растения'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: const OrchidIllustration(height: 280),
            ),
            const SizedBox(height: 28),
            Text(
              orchid.name,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              orchid.latinName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.accent,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              orchid.description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white70,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Условия ухода',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            _CareTile(
              icon: Icons.water_drop_outlined,
              title: 'Следующий полив',
              value: orchid.nextWatering,
            ),
            _CareTile(
              icon: Icons.light_mode_outlined,
              title: 'Освещение',
              value: orchid.light,
            ),
            _CareTile(
              icon: Icons.thermostat_rounded,
              title: 'Температура',
              value: orchid.temperature,
            ),
            _CareTile(
              icon: Icons.water_outlined,
              title: 'Влажность',
              value: orchid.humidity,
            ),
          ],
        ),
      ),
    );
  }
}

class _CareTile extends StatelessWidget {
  const _CareTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.white60)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
