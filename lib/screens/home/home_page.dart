import 'package:flutter/material.dart';

import '../../data/demo_orchids.dart';
import '../../models/navigation_item.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/orchid_card.dart';
import '../collection/collection_page.dart';
import '../orchid/orchid_details_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const _items = <NavigationItem>[
    NavigationItem(Icons.home_rounded, 'Главная'),
    NavigationItem(Icons.local_florist_rounded, 'Коллекция'),
    NavigationItem(Icons.calendar_month_rounded, 'Уход'),
    NavigationItem(Icons.person_rounded, 'Профиль'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 24,
        title: const Text(
          'Орхолог',
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 28,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
            letterSpacing: -.7,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Уведомления',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: List.generate(
            _items.length,
            (index) => switch (index) {
              0 => HomeContent(onOpenOrchid: _openOrchid),
              1 => const CollectionPage(),
              _ => EmptySection(title: _items[index].label),
            },
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        items: _items,
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }

  void _openOrchid() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const OrchidDetailsPage(orchid: demoOrchid),
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key, required this.onOpenOrchid});

  final VoidCallback onOpenOrchid;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Добрый день!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 30,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Сегодня отличный день, чтобы проверить своих зелёных питомцев.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white60,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 30),
              OrchidCard(orchid: demoOrchid, onTap: onOpenOrchid),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptySection extends StatelessWidget {
  const EmptySection({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: Colors.white54,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
