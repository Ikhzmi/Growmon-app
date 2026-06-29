import '../models/child_model.dart';
import '../models/growth_data_model.dart';
import '../models/kpsp_result_model.dart';

class MockData {
  MockData._();

  static final List<ChildModel> children = [];

  static final List<GrowthDataModel> growthRecords = [];

  static KpspResultModel? kpspResult;

  static const int totalChildren = 0;
  static const int gizibaik     = 0;
  static const int giziKurang   = 0;
  static const int giziBuruk    = 0;
}
