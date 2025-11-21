import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:streetbite/data/repositories/vendor_repository.dart';
import 'package:streetbite/logic/vendor/vendor_event.dart';
import 'package:streetbite/logic/vendor/vendor_state.dart';

class VendorBloc extends Bloc<VendorEvent, VendorState> {
  final VendorRepository _vendorRepository;

  VendorBloc({required VendorRepository vendorRepository})
      : _vendorRepository = vendorRepository,
        super(const VendorState()) {
    on<VendorLoadNearby>(_onVendorLoadNearby);
    on<VendorSearch>(_onVendorSearch);
  }

  Future<void> _onVendorLoadNearby(
    VendorLoadNearby event,
    Emitter<VendorState> emit,
  ) async {
    emit(state.copyWith(status: VendorStatus.loading));
    try {
      final vendors = await _vendorRepository.getNearbyVendors(
        event.latitude,
        event.longitude,
        radiusInMeters: event.radius,
      );
      emit(state.copyWith(status: VendorStatus.success, vendors: vendors));
    } catch (e) {
      emit(state.copyWith(status: VendorStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onVendorSearch(
    VendorSearch event,
    Emitter<VendorState> emit,
  ) async {
    emit(state.copyWith(status: VendorStatus.loading));
    try {
      final vendors = await _vendorRepository.searchVendors(event.query);
      emit(state.copyWith(status: VendorStatus.success, vendors: vendors));
    } catch (e) {
      emit(state.copyWith(status: VendorStatus.failure, errorMessage: e.toString()));
    }
  }
}
