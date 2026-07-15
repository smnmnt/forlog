enum FlowerSort {
  newest('Сначала новые'),
  oldest('Сначала старые'),
  nameAZ('По названию (А - Я)'),
  nameZA('По названию (Я - А)');

  const FlowerSort(this.label);
  final String label;
}

enum FlowerFilter {
  active('Активные'),
  all('Все'),
  archived('Архив');

  const FlowerFilter(this.label);
  final String label;
}

enum CollectionView { list, grid }
