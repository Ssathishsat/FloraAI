import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/failures.dart';
import '../core/network/api_client.dart';
import '../models/plant_identification_model.dart';
import '../models/plant_detail_model.dart';
import '../models/scan_history_model.dart';

final plantServiceProvider = Provider<PlantService>((ref) => PlantService(ref.read(dioProvider)));

class PlantService {
  final Dio _dio;
  PlantService(this._dio);

  Future<PlantIdentificationModel> identifyPlant(File imageFile) async {
    final ext = imageFile.path.split('.').last.toLowerCase();
    if (!AppConstants.allowedImageExtensions.contains(ext)) {
      throw const ImageFailure(message: 'Unsupported file type. Use JPG, PNG, or WEBP.');
    }
    final size = await imageFile.length();
    if (size > AppConstants.maxImageSizeBytes) {
      throw const ImageFailure(message: 'Image exceeds the 10 MB limit.');
    }
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(imageFile.path, filename: 'plant_scan.$ext'),
      });
      final r = await _dio.post(AppConstants.plantsIdentify, data: formData);
      return PlantIdentificationModel.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<PlantDetailModel> getPlantDetail(String plantId) async {
    try {
      final r = await _dio.get('${AppConstants.apiPrefix}/plants/$plantId');
      return PlantDetailModel.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<List<PlantDetailModel>> searchPlants(String query) async {
    try {
      final r = await _dio.get(AppConstants.plantsSearch, queryParameters: {'q': query});
      return (r.data as List<dynamic>)
          .map((e) => PlantDetailModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<List<ScanHistoryItem>> getScanHistory() async {
    try {
      final r = await _dio.get(AppConstants.plantHistory);
      return (r.data as List<dynamic>)
          .map((e) => ScanHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<void> deleteScan(String scanId) async {
    try {
      await _dio.delete('${AppConstants.plantHistory}/$scanId');
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }
}
