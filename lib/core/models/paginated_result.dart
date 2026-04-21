/// Generic paginated result wrapper.
class PaginatedResult<T> {
  const PaginatedResult({
    required this.items,
    required this.totalItems,
    required this.totalPages,
    required this.currentPage,
  });

  final List<T> items;
  final int totalItems;
  final int totalPages;
  final int currentPage;

  bool get hasMore => currentPage < totalPages;

  bool get isEmpty => items.isEmpty;

  PaginatedResult<T> appendPage(PaginatedResult<T> nextPage) {
    return PaginatedResult<T>(
      items: [...items, ...nextPage.items],
      totalItems: nextPage.totalItems,
      totalPages: nextPage.totalPages,
      currentPage: nextPage.currentPage,
    );
  }
}
