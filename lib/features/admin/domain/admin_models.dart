import 'package:cloud_firestore/cloud_firestore.dart';

/// Data untuk card statistik admin dashboard
class AdminStats {
  const AdminStats({
    required this.total,
    required this.gizibaik,
    required this.gizikurang,
    required this.giziburuk,
    required this.gizilebih,
    required this.belumDiukur,
  });

  final int total;
  final int gizibaik;
  final int gizikurang;
  final int giziburuk;
  final int gizilebih; // over + obese
  final int belumDiukur; // no growth records

  AdminStats copyWith({
    int? total,
    int? gizibaik,
    int? gizikurang,
    int? giziburuk,
    int? gizilebih,
    int? belumDiukur,
  }) {
    return AdminStats(
      total: total ?? this.total,
      gizibaik: gizibaik ?? this.gizibaik,
      gizikurang: gizikurang ?? this.gizikurang,
      giziburuk: giziburuk ?? this.giziburuk,
      gizilebih: gizilebih ?? this.gizilebih,
      belumDiukur: belumDiukur ?? this.belumDiukur,
    );
  }

  static const empty = AdminStats(
    total: 0,
    gizibaik: 0,
    gizikurang: 0,
    giziburuk: 0,
    gizilebih: 0,
    belumDiukur: 0,
  );
}

/// Satu baris data pada tabel admin — ringkasan per anak
class AdminChildEntry {
  const AdminChildEntry({
    required this.childId,
    required this.childName,
    required this.parentName,
    required this.parentUid,
    required this.ageMonths,
    required this.gender,
    this.city,
    this.nutritionalStatus,
    this.kpspInterpretation,
    this.lastMeasuredAt,
  });

  final String childId;
  final String childName;
  final String parentName;
  final String parentUid;
  final int ageMonths;
  final String gender; // 'L' | 'P'
  final String? city;
  final String? nutritionalStatus; // 'good' | 'under' | 'severe' | ...
  final String? kpspInterpretation; // 'appropriate' | 'doubtful' | 'deviation'
  final DateTime? lastMeasuredAt;

  /// Label tampilan status gizi untuk DataTable
  String get nutritionLabel {
    return switch (nutritionalStatus) {
      'good' => 'Gizi Baik',
      'under' => 'Gizi Kurang',
      'severe' => 'Gizi Buruk',
      'risk' => 'Risiko Lebih',
      'over' => 'Gizi Lebih',
      'obese' => 'Obesitas',
      _ => 'Belum diukur',
    };
  }

  /// Label tampilan hasil KPSP untuk DataTable
  String get kpspLabel {
    return switch (kpspInterpretation) {
      'appropriate' => 'Sesuai',
      'doubtful' => 'Meragukan',
      'deviation' => 'Penyimpangan',
      _ => '-',
    };
  }

  /// Copy with method for updating health data
  AdminChildEntry copyWith({
    String? childId,
    String? childName,
    String? parentName,
    String? parentUid,
    int? ageMonths,
    String? gender,
    String? city,
    String? nutritionalStatus,
    String? kpspInterpretation,
    DateTime? lastMeasuredAt,
    bool updateNutritionalStatus = false,
    bool updateKpspInterpretation = false,
    bool updateLastMeasuredAt = false,
  }) {
    return AdminChildEntry(
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      parentName: parentName ?? this.parentName,
      parentUid: parentUid ?? this.parentUid,
      ageMonths: ageMonths ?? this.ageMonths,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      nutritionalStatus:
          updateNutritionalStatus ? nutritionalStatus : this.nutritionalStatus,
      kpspInterpretation:
          updateKpspInterpretation
              ? kpspInterpretation
              : this.kpspInterpretation,
      lastMeasuredAt:
          updateLastMeasuredAt ? lastMeasuredAt : this.lastMeasuredAt,
    );
  }
}

/// State untuk daftar anak di admin (paginasi)
class AdminListState {
  const AdminListState({
    this.entries = const [],
    this.lastDocument,
    this.hasMore = true,
    this.isLoading = false,
    this.searchQuery = '',
    this.statusFilter,
    this.cityFilter,
    this.error,
  });

  final List<AdminChildEntry> entries;
  final DocumentSnapshot? lastDocument;
  final bool hasMore;
  final bool isLoading;
  final String searchQuery;
  final String? statusFilter; // null = semua
  final String? cityFilter; // null = semua kota
  final String? error;

  AdminListState copyWith({
    List<AdminChildEntry>? entries,
    DocumentSnapshot? lastDocument,
    bool clearLastDoc = false,
    bool? hasMore,
    bool? isLoading,
    String? searchQuery,
    String? statusFilter,
    bool clearFilter = false,
    String? cityFilter,
    bool clearCityFilter = false,
    String? error,
    bool clearError = false,
  }) {
    return AdminListState(
      entries: entries ?? this.entries,
      lastDocument: clearLastDoc ? null : (lastDocument ?? this.lastDocument),
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
      cityFilter: clearCityFilter ? null : (cityFilter ?? this.cityFilter),
      error: clearError ? null : (error ?? this.error),
    );
  }

  static const initial = AdminListState();
}
