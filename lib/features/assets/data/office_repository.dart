import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../models/office_model.dart';

class OfficeRepository {
  final Dio _dio;

  OfficeRepository({required Dio dio}) : _dio = dio;

  Future<List<OfficeModel>> fetchByCollege(String collegeId) async {
    final response = await _dio.get(
      ApiConstants.offices,
      queryParameters: {
        'collegeId': collegeId,
        'limit': 1000,
      },
    );

    final data = response.data;

    final List<dynamic> items;

    if (data is List) {
      items = data;
    } else if (data is Map && data['results'] is List) {
      items = data['results'] as List<dynamic>;
    } else if (data is Map && data['data'] is List) {
      items = data['data'] as List<dynamic>;
    } else if (data is Map && data['items'] is List) {
      items = data['items'] as List<dynamic>;
    } else {
      items = [];
    }

    return items
        .whereType<Map>()
        .map(
          (item) => OfficeModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}
