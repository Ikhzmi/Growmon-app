
/// Data untuk card statistik admin dashboard
class AdminStats {
  const AdminStats({
    required this.total,
    required this.gizibaik,
    required this.gizikurang,
    required this.giziburuk,
    required this.berisikogizilebih,
    required this.gizilebih,
    required this.obesitas,
    required this.belumDiukur,
  });

  final int total;
  final int gizibaik;
  final int gizikurang;
  final int giziburuk;
  final int berisikogizilebih;
  final int gizilebih;
  final int obesitas;
  final int belumDiukur;

  AdminStats copyWith({
    int? total,
    int? gizibaik,
    int? gizikurang,
    int? giziburuk,
    int? berisikogizilebih,
    int? gizilebih,
    int? obesitas,
    int? belumDiukur,
  }) {
    return AdminStats(
      total: total ?? this.total,
      gizibaik: gizibaik ?? this.gizibaik,
      gizikurang: gizikurang ?? this.gizikurang,
      giziburuk: giziburuk ?? this.giziburuk,
      berisikogizilebih: berisikogizilebih ?? this.berisikogizilebih,
      gizilebih: gizilebih ?? this.gizilebih,
      obesitas: obesitas ?? this.obesitas,
      belumDiukur: belumDiukur ?? this.belumDiukur,
    );
  }

  static const empty = AdminStats(
    total: 0,
    gizibaik: 0,
    gizikurang: 0,
    giziburuk: 0,
    berisikogizilebih: 0,
    gizilebih: 0,
    obesitas: 0,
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
    this.province,
    this.district,
    this.village,
    this.weightForHeight,
    this.weightForHeightStatus,
    this.kpspInterpretation,
    this.lastMeasuredAt,
    this.heightForAge,
    this.createdAt,
  });

  final String childId;
  final String childName;
  final String parentName;
  final String parentUid;
  final int ageMonths;
  final String gender;
  final String? city;
  final String? province;
  final String? district;
  final String? village;
  final String? weightForHeight;
  final String? weightForHeightStatus;
  final String? kpspInterpretation;
  final DateTime? lastMeasuredAt;
  final String? heightForAge;
  final DateTime? createdAt;


  Map<String, dynamic> toJson() => {
        'childId': childId,
        'childName': childName,
        'parentName': parentName,
        'parentUid': parentUid,
        'ageMonths': ageMonths,
        'gender': gender,
        'city': city,
        'province': province,
        'district': district,
        'village': village,
        'weightForHeight': weightForHeight,
        'weightForHeightStatus': weightForHeightStatus,
        'kpspInterpretation': kpspInterpretation,
        'lastMeasuredAt': lastMeasuredAt?.toIso8601String(),
        'heightForAge': heightForAge,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory AdminChildEntry.fromJson(Map<String, dynamic> json) =>
      AdminChildEntry(
        childId: json['childId'] as String,
        childName: json['childName'] as String,
        parentName: json['parentName'] as String,
        parentUid: json['parentUid'] as String,
        ageMonths: json['ageMonths'] as int,
        gender: json['gender'] as String,
        city: json['city'] as String?,
        province: json['province'] as String?,
        district: json['district'] as String? ?? json['kecamatan'] as String?,
        village: json['village'] as String? ?? json['kelurahan'] as String?,
        weightForHeight: json['weightForHeight'] as String?,
        weightForHeightStatus: json['weightForHeightStatus'] as String?,
        kpspInterpretation: json['kpspInterpretation'] as String?,
        lastMeasuredAt: json['lastMeasuredAt'] != null
            ? DateTime.tryParse(json['lastMeasuredAt'] as String)
            : null,
        heightForAge: json['heightForAge'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String)
            : null,
      );

  /// Label tampilan status BB/TB atau BB/PB untuk DataTable
  String get bbtbLabel {
    return switch (weightForHeightStatus) {
      'normal' || 'good' => 'Gizi Baik',
      'possibleOverweight' => 'Berisiko Gizi Lebih',
      'wasted' || 'underweight' => 'Gizi Kurang',
      'overweight' => 'Gizi Lebih',
      'obese' => 'Obesitas',
      'severelyWasted' || 'severe' => 'Gizi Buruk',
      _ => 'Belum Diukur',
    };
  }

  /// Label tampilan hasil KPSP untuk DataTable
  String get kpspLabel {
    return switch (kpspInterpretation) {
      'appropriate' => 'Sesuai',
      'doubtful' => 'Meragukan',
      'deviation' => 'Penyimpangan',
      _ => 'Belum Tes',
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
    String? province,
    String? district,
    String? village,
    String? weightForHeight,
    String? weightForHeightStatus,
    String? kpspInterpretation,
    DateTime? lastMeasuredAt,
    String? heightForAge,
    DateTime? createdAt,
    bool updateWeightForHeight = false,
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
      province: province ?? this.province,
      district: district ?? this.district,
      village: village ?? this.village,
      weightForHeight:
          updateWeightForHeight ? weightForHeight : this.weightForHeight,
      weightForHeightStatus:
          updateWeightForHeight ? weightForHeightStatus : this.weightForHeightStatus,
      kpspInterpretation:
          updateKpspInterpretation
              ? kpspInterpretation
              : this.kpspInterpretation,
      lastMeasuredAt:
          updateLastMeasuredAt ? lastMeasuredAt : this.lastMeasuredAt,
      heightForAge: heightForAge ?? this.heightForAge,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Opsi urutan data anak di dashboard admin
enum AdminSort {
  newest('Terbaru'),
  oldest('Terlama');

  const AdminSort(this.label);

  final String label;
}

/// State untuk daftar anak di admin (paginasi), termasuk filter yang sedang aktif
class AdminListState {
  const AdminListState({
    this.entries = const [],
    this.lastDocument,
    this.hasMore = true,
    this.isLoading = false,
    this.searchQuery = '',
    this.statusFilter,
    this.provinceFilter,
    this.cityFilter,
    this.districtFilter,
    this.villageFilter,
    this.sort = AdminSort.newest,
    this.error,
  });

  final List<AdminChildEntry> entries;
  final dynamic lastDocument;
  final bool hasMore;
  final bool isLoading;
  final String searchQuery;

  /// Label status gizi tabel (mis. `'Gizi Baik'`), null = semua status.
  final String? statusFilter;
  final String? provinceFilter;
  final String? cityFilter;
  final String? districtFilter;
  final String? villageFilter;
  final AdminSort sort;
  final String? error;

  /// True bila ada filter/search yang menyempitkan data
  bool get hasActiveFilter =>
      searchQuery.isNotEmpty ||
      statusFilter != null ||
      provinceFilter != null ||
      cityFilter != null ||
      districtFilter != null ||
      villageFilter != null;

  AdminListState copyWith({
    List<AdminChildEntry>? entries,
    dynamic lastDocument,
    bool clearLastDoc = false,
    bool? hasMore,
    bool? isLoading,
    String? searchQuery,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? provinceFilter,
    bool clearProvinceFilter = false,
    String? cityFilter,
    bool clearCityFilter = false,
    String? districtFilter,
    bool clearDistrictFilter = false,
    String? villageFilter,
    bool clearVillageFilter = false,
    AdminSort? sort,
    String? error,
    bool clearError = false,
  }) {
    return AdminListState(
      entries: entries ?? this.entries,
      lastDocument: clearLastDoc ? null : (lastDocument ?? this.lastDocument),
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      provinceFilter:
          clearProvinceFilter ? null : (provinceFilter ?? this.provinceFilter),
      cityFilter: clearCityFilter ? null : (cityFilter ?? this.cityFilter),
      districtFilter:
          clearDistrictFilter ? null : (districtFilter ?? this.districtFilter),
      villageFilter:
          clearVillageFilter ? null : (villageFilter ?? this.villageFilter),
      sort: sort ?? this.sort,
      error: clearError ? null : (error ?? this.error),
    );
  }

  static const initial = AdminListState();
}

/// Detail lengkap anak untuk admin child detail screen
class AdminChildDetail {
  const AdminChildDetail({
    required this.childId,
    required this.childName,
    required this.childGender,
    required this.ageMonths,
    required this.city,
    required this.immunizations,
    required this.growthRecords,
    required this.kpspRecords,
  });

  final String childId;
  final String childName;
  final String childGender;
  final int ageMonths;
  final String? city;
  final List<String> immunizations;
  final List<AdminGrowthRecord> growthRecords;
  final List<AdminKpspRecord> kpspRecords;
}

/// Record pertumbuhan untuk admin
class AdminGrowthRecord {
  const AdminGrowthRecord({
    required this.date,
    required this.weight,
    required this.height,
    required this.nutritionalStatus,
    required this.weightForAge,
    required this.weightForHeight,
    required this.weightForHeightStatus,
    required this.heightForAge,
    required this.ageMonths,
  });

  final DateTime? date;
  final double? weight;
  final double? height;
  final String? nutritionalStatus;
  final String? weightForAge;
  final String? weightForHeight;
  final String? weightForHeightStatus;
  final String? heightForAge;
  final int? ageMonths;
}

/// Record KPSP untuk admin
class AdminKpspRecord {
  const AdminKpspRecord({
    required this.date,
    required this.score,
    required this.interpretation,
  });

  final DateTime? date;
  final int score;
  final String? interpretation;
}
