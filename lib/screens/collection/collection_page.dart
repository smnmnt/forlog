import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/flower.dart';
import '../../models/flower_query.dart';
import '../../repositories/flower_repository.dart';
import '../../widgets/flower_image.dart';
import 'flower_details_page.dart';
import 'flower_form_page.dart';

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  final _repository = FlowerRepository();
  final _searchController = TextEditingController();
  late Future<List<Flower>> _flowers;
  Timer? _searchDebounce;
  FlowerSort _sort = FlowerSort.nameAZ;
  FlowerFilter _filter = FlowerFilter.active;
  CollectionView _view = CollectionView.list;

  @override
  void initState() {
    super.initState();
    _flowers = _queryFlowers();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          _CollectionControls(
            searchController: _searchController,
            sort: _sort,
            filter: _filter,
            view: _view,
            onSearchChanged: _onSearchChanged,
            onClearSearch: _clearSearch,
            onSortChanged: (value) {
              if (value == null) return;
              setState(() => _sort = value);
              _reload();
            },
            onFilterChanged: (value) {
              setState(() => _filter = value);
              _reload();
            },
            onViewChanged: (value) => setState(() => _view = value),
          ),
          Expanded(
            child: FutureBuilder<List<Flower>>(
              future: _flowers,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return _ErrorState(error: snapshot.error, onRetry: _reload);
                }
                final flowers = snapshot.data ?? const [];
                if (flowers.isEmpty) {
                  return _EmptyState(
                    hasSearch: _searchController.text.isNotEmpty,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 16, 10),
                      child: Text(
                        'Найдено: ${flowers.length}',
                        style: const TextStyle(color: Colors.white54),
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refresh,
                        child: _view == CollectionView.list
                            ? _FlowerList(flowers: flowers, onOpen: _openFlower)
                            : _FlowerGrid(
                                flowers: flowers,
                                onOpen: _openFlower,
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Добавить растение',
        onPressed: _create,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<List<Flower>> _queryFlowers() => _repository.getAll(
    search: _searchController.text,
    sort: _sort,
    filter: _filter,
  );

  void _reload() {
    setState(() {
      _flowers = _queryFlowers();
    });
  }

  Future<void> _refresh() async {
    final flowers = await _queryFlowers();
    if (mounted) {
      setState(() {
        _flowers = Future.value(flowers);
      });
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), _reload);
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    _reload();
  }

  Future<void> _create() async {
    final flower = await Navigator.of(
      context,
    ).push<Flower>(MaterialPageRoute(builder: (_) => const FlowerFormPage()));
    if (flower == null) return;
    await _repository.create(flower);
    _reload();
  }

  Future<void> _openFlower(Flower flower) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            FlowerDetailsPage(flower: flower, repository: _repository),
      ),
    );
    _reload();
  }
}

class _CollectionControls extends StatelessWidget {
  const _CollectionControls({
    required this.searchController,
    required this.sort,
    required this.filter,
    required this.view,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onSortChanged,
    required this.onFilterChanged,
    required this.onViewChanged,
  });

  final TextEditingController searchController;
  final FlowerSort sort;
  final FlowerFilter filter;
  final CollectionView view;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<FlowerSort?> onSortChanged;
  final ValueChanged<FlowerFilter> onFilterChanged;
  final ValueChanged<CollectionView> onViewChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Поиск по названию и заметкам',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: searchController,
                builder: (context, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Очистить поиск',
                        onPressed: onClearSearch,
                        icon: const Icon(Icons.close),
                      ),
              ),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.sort_rounded, size: 20, color: Colors.white54),
              const SizedBox(width: 8),
              const Text(
                'Сортировка:',
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<FlowerSort>(
                    value: sort,
                    isExpanded: true,
                    items: FlowerSort.values
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: Text(item.label),
                          ),
                        )
                        .toList(),
                    onChanged: onSortChanged,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _ViewToggle(view: view, onChanged: onViewChanged),
            ],
          ),
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: FlowerFilter.values
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.label),
                        selected: filter == item,
                        onSelected: (_) => onFilterChanged(item),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.view, required this.onChanged});

  final CollectionView view;
  final ValueChanged<CollectionView> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<CollectionView>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(
          value: CollectionView.list,
          icon: Icon(Icons.view_list_rounded),
          tooltip: 'Список',
        ),
        ButtonSegment(
          value: CollectionView.grid,
          icon: Icon(Icons.grid_view_rounded),
          tooltip: 'Сетка',
        ),
      ],
      selected: {view},
      onSelectionChanged: (selection) => onChanged(selection.first),
      style: const ButtonStyle(
        visualDensity: VisualDensity(horizontal: -3, vertical: -3),
      ),
    );
  }
}

class _FlowerList extends StatelessWidget {
  const _FlowerList({required this.flowers, required this.onOpen});

  final List<Flower> flowers;
  final ValueChanged<Flower> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      itemCount: flowers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final flower = flowers[index];
        return _FlowerTile(flower: flower, onTap: () => onOpen(flower));
      },
    );
  }
}

class _FlowerGrid extends StatelessWidget {
  const _FlowerGrid({required this.flowers, required this.onOpen});

  final List<Flower> flowers;
  final ValueChanged<Flower> onOpen;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisExtent: 250,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: flowers.length,
      itemBuilder: (context, index) {
        final flower = flowers[index];
        return _FlowerGridCard(flower: flower, onTap: () => onOpen(flower));
      },
    );
  }
}

class _FlowerGridCard extends StatelessWidget {
  const _FlowerGridCard({required this.flower, required this.onTap});

  final Flower flower;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 150,
              width: double.infinity,
              child: FlowerImage(imageName: flower.imageName),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      flower.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _flowerSubtitle(flower),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, size: 18),
                      ],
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
}

class _FlowerTile extends StatelessWidget {
  const _FlowerTile({required this.flower, required this.onTap});

  final Flower flower;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 48,
            height: 48,
            child: FlowerImage(imageName: flower.imageName),
          ),
        ),
        title: Text(flower.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(_flowerSubtitle(flower)),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

String _flowerSubtitle(Flower flower) {
  final parts = [
    if (flower.size?.trim().isNotEmpty == true) flower.size!,
    if (flower.archived) 'В архиве',
  ];
  return parts.isEmpty ? 'Без дополнительных данных' : parts.join(' · ');
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasSearch});

  final bool hasSearch;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasSearch
                  ? Icons.search_off_rounded
                  : Icons.local_florist_outlined,
              size: 52,
              color: Colors.white38,
            ),
            const SizedBox(height: 12),
            Text(
              hasSearch ? 'Ничего не найдено' : 'В этой категории нет растений',
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storage_rounded, size: 52, color: Colors.white54),
            const SizedBox(height: 16),
            const Text('Не удалось открыть базу данных'),
            const SizedBox(height: 8),
            Text('$error', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}
