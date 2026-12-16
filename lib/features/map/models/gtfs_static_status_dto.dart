class GtfsStaticStatusDto {
  const GtfsStaticStatusDto({
    required this.loaded,
    this.loadedAt,
    required this.routesCount,
    required this.stopsCount,
  });

  final bool loaded;
  final DateTime? loadedAt;
  final int routesCount;
  final int stopsCount;

  factory GtfsStaticStatusDto.fromJson(Map<String, dynamic> json) {
    final rawLoadedAt = json['loadedAt'];
    return GtfsStaticStatusDto(
      loaded: json['loaded'] as bool? ?? false,
      loadedAt: rawLoadedAt is String ? DateTime.tryParse(rawLoadedAt) : null,
      routesCount: (json['routesCount'] as num?)?.toInt() ?? 0,
      stopsCount: (json['stopsCount'] as num?)?.toInt() ?? 0,
    );
  }
}
