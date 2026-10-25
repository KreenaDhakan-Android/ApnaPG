class PgDataService {
  PgDataService._();

  static final List<Map<String, dynamic>> pgs = [];
  static int selectedIndex = -1;

  /// Adds a PG (or updates it if it already exists) and returns its index.
  static int addOrUpdate(Map<String, dynamic> pg) {
    final data = Map<String, dynamic>.from(pg);

    data['id'] ??= DateTime.now().microsecondsSinceEpoch.toString();

    final existing = pgs.indexWhere((p) => p['id'] == data['id']);

    if (existing != -1) {
      pgs[existing] = {...pgs[existing], ...data};
      return existing;
    }

    pgs.add(data);
    return pgs.length - 1;
  }
}