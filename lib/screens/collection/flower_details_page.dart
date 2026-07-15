import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/flower.dart';
import '../../models/flower_photo.dart';
import '../../repositories/flower_repository.dart';
import '../../widgets/flower_image.dart';
import 'flower_form_page.dart';

class FlowerDetailsPage extends StatefulWidget {
  const FlowerDetailsPage({
    super.key,
    required this.flower,
    required this.repository,
  });

  final Flower flower;
  final FlowerRepository repository;

  @override
  State<FlowerDetailsPage> createState() => _FlowerDetailsPageState();
}

class _FlowerDetailsPageState extends State<FlowerDetailsPage> {
  late Flower _flower;
  late Future<List<FlowerPhoto>> _photos;

  @override
  void initState() {
    super.initState();
    _flower = widget.flower;
    _photos = _loadPhotos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Карточка растения'),
        actions: [
          IconButton(
            tooltip: 'Изменить',
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Удалить',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          FutureBuilder<List<FlowerPhoto>>(
            future: _photos,
            builder: (context, snapshot) {
              final imageNames =
                  snapshot.data?.map((photo) => photo.imageName).toList() ??
                  const <String>[];
              return _FlowerGallery(
                imageNames: imageNames.isEmpty && _flower.imageName != null
                    ? [_flower.imageName!]
                    : imageNames,
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            _flower.name,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (_flower.archived) ...[
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: Chip(label: Text('В архиве')),
            ),
          ],
          const SizedBox(height: 20),
          _Property(
            icon: Icons.calendar_today_outlined,
            title: 'Дата появления',
            value: _formatDate(_flower.dateOfBirth) ?? 'Не указана',
          ),
          _Property(
            icon: Icons.straighten_outlined,
            title: 'Размер',
            value: _flower.size?.trim().isNotEmpty == true
                ? _flower.size!
                : 'Не указан',
          ),
          if (_flower.notes?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 20),
            Text(
              'Заметки',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              _flower.notes!,
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _edit() async {
    final result = await Navigator.of(context).push<Flower>(
      MaterialPageRoute(builder: (_) => FlowerFormPage(flower: _flower)),
    );
    if (result == null) return;
    await widget.repository.update(result);
    if (mounted) setState(() => _flower = result);
  }

  Future<List<FlowerPhoto>> _loadPhotos() {
    final id = _flower.id;
    return id == null
        ? Future.value(const [])
        : widget.repository.getPhotos(id);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить растение?'),
        content: Text(
          '«${_flower.name}» будет удалено без возможности отмены.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || _flower.id == null) return;
    await widget.repository.delete(_flower.id!);
    if (mounted) Navigator.of(context).pop(true);
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}

class _FlowerGallery extends StatefulWidget {
  const _FlowerGallery({required this.imageNames});

  final List<String> imageNames;

  @override
  State<_FlowerGallery> createState() => _FlowerGalleryState();
}

class _FlowerGalleryState extends State<_FlowerGallery> {
  final _controller = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.imageNames;
    if (images.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: const SizedBox(height: 300, child: FlowerImage(imageName: null)),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 300,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: images.length,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemBuilder: (context, index) => GestureDetector(
                    onTap: () => _openFullscreen(context, index),
                    child: Hero(
                      tag: 'flower-photo-${images[index]}-$index',
                      child: SizedBox.expand(
                        child: FlowerImage(imageName: images[index]),
                      ),
                    ),
                  ),
                ),
                if (images.length > 1) ...[
                  Positioned(
                    left: 10,
                    top: 126,
                    child: _GalleryArrow(
                      icon: Icons.chevron_left,
                      tooltip: 'Предыдущее изображение',
                      onPressed: _currentIndex == 0
                          ? null
                          : () => _controller.previousPage(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                            ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 126,
                    child: _GalleryArrow(
                      icon: Icons.chevron_right,
                      tooltip: 'Следующее изображение',
                      onPressed: _currentIndex == images.length - 1
                          ? null
                          : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                            ),
                    ),
                  ),
                ],
                Positioned(
                  right: 12,
                  top: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.open_in_full, size: 18),
                    ),
                  ),
                ),
                if (images.length > 1)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text('${_currentIndex + 1} / ${images.length}'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (images.length > 1 && images.length <= 8) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: index == _currentIndex ? 18 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: index == _currentIndex
                      ? AppColors.accent
                      : Colors.white24,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _openFullscreen(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _FullscreenGallery(
          imageNames: widget.imageNames,
          initialIndex: index,
        ),
      ),
    );
  }
}

class _GalleryArrow extends StatelessWidget {
  const _GalleryArrow({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: Colors.black54,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.black26,
        disabledForegroundColor: Colors.white30,
      ),
    );
  }
}

class _FullscreenGallery extends StatefulWidget {
  const _FullscreenGallery({
    required this.imageNames,
    required this.initialIndex,
  });

  final List<String> imageNames;
  final int initialIndex;

  @override
  State<_FullscreenGallery> createState() => _FullscreenGalleryState();
}

class _FullscreenGalleryState extends State<_FullscreenGallery> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('${_currentIndex + 1} из ${widget.imageNames.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.imageNames.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) => InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          child: Center(
            child: Hero(
              tag: 'flower-photo-${widget.imageNames[index]}-$index',
              child: SizedBox.expand(
                child: FlowerImage(
                  imageName: widget.imageNames[index],
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: widget.imageNames.length > 1
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GalleryArrow(
                  icon: Icons.chevron_left,
                  tooltip: 'Предыдущее изображение',
                  onPressed: _currentIndex == 0
                      ? null
                      : () => _controller.previousPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        ),
                ),
                const SizedBox(width: 16),
                _GalleryArrow(
                  icon: Icons.chevron_right,
                  tooltip: 'Следующее изображение',
                  onPressed: _currentIndex == widget.imageNames.length - 1
                      ? null
                      : () => _controller.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        ),
                ),
              ],
            )
          : null,
    );
  }
}

class _Property extends StatelessWidget {
  const _Property({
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
          Icon(icon, color: AppColors.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.white60)),
          ),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
