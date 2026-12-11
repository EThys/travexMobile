class ApiListMetaModel {
  final int? currentPage;
  final int? lastPage;
  final int? perPage;
  final int? total;

  const ApiListMetaModel({
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
  });

  factory ApiListMetaModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ApiListMetaModel();
    return ApiListMetaModel(
      currentPage: _asInt(json['current_page']),
      lastPage: _asInt(json['last_page']),
      perPage: _asInt(json['per_page']),
      total: _asInt(json['total']),
    );
  }
}

int? _asInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  return int.tryParse(v.toString());
}
