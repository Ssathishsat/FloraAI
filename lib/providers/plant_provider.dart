import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/plant_identification_model.dart';
import '../models/plant_detail_model.dart';
import '../models/scan_history_model.dart';
import '../services/plant_service.dart';
import '../core/errors/failures.dart';

enum IdentificationStatus { idle, loading, success, needsBetterImage, error }

class IdentificationState {
  final IdentificationStatus status;
  final PlantIdentificationModel? result;
  final String? errorMessage;
  final File? pendingImage;
  const IdentificationState({this.status = IdentificationStatus.idle,
      this.result, this.errorMessage, this.pendingImage});
  IdentificationState copyWith({IdentificationStatus? status,
      PlantIdentificationModel? result, String? errorMessage, File? pendingImage}) =>
      IdentificationState(
          status: status ?? this.status, result: result ?? this.result,
          errorMessage: errorMessage, pendingImage: pendingImage ?? this.pendingImage);
}

class IdentificationNotifier extends StateNotifier<IdentificationState> {
  final PlantService _service;
  IdentificationNotifier(this._service) : super(const IdentificationState());

  Future<void> identify(File file) async {
    state = state.copyWith(status: IdentificationStatus.loading, pendingImage: file);
    try {
      final result = await _service.identifyPlant(file);
      state = state.copyWith(
          status: result.needsBetterImage
              ? IdentificationStatus.needsBetterImage : IdentificationStatus.success,
          result: result);
    } on Failure catch (e) {
      state = state.copyWith(status: IdentificationStatus.error, errorMessage: e.message);
    }
  }

  void reset() => state = const IdentificationState();
}

final identificationProvider =
    StateNotifierProvider<IdentificationNotifier, IdentificationState>(
        (ref) => IdentificationNotifier(ref.read(plantServiceProvider)));

final plantDetailProvider =
    FutureProvider.family<PlantDetailModel, String>((ref, id) async =>
        ref.read(plantServiceProvider).getPlantDetail(id));

final plantSearchProvider =
    FutureProvider.family<List<PlantDetailModel>, String>((ref, q) async {
  if (q.length < 2) return [];
  return ref.read(plantServiceProvider).searchPlants(q);
});

class ScanHistoryNotifier
    extends StateNotifier<AsyncValue<List<ScanHistoryItem>>> {
  final PlantService _service;
  ScanHistoryNotifier(this._service) : super(const AsyncLoading()) { load(); }

  Future<void> load() async {
    state = const AsyncLoading();
    try {
      state = AsyncData(await _service.getScanHistory());
    } on Failure catch (e) { state = AsyncError(e, StackTrace.current); }
  }

  Future<void> delete(String scanId) async {
    try {
      await _service.deleteScan(scanId);
      final current = state.valueOrNull ?? [];
      state = AsyncData(current.where((s) => s.scanId != scanId).toList());
    } catch (_) {}
  }
}

final scanHistoryProvider =
    StateNotifierProvider<ScanHistoryNotifier, AsyncValue<List<ScanHistoryItem>>>(
        (ref) => ScanHistoryNotifier(ref.read(plantServiceProvider)));
