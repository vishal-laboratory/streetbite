import 'package:equatable/equatable.dart';
import 'package:streetbite/data/models/vendor_model.dart';

enum VendorStatus { initial, loading, success, failure }

class VendorState extends Equatable {
  final VendorStatus status;
  final List<VendorModel> vendors;
  final String? errorMessage;

  const VendorState({
    this.status = VendorStatus.initial,
    this.vendors = const <VendorModel>[],
    this.errorMessage,
  });

  VendorState copyWith({
    VendorStatus? status,
    List<VendorModel>? vendors,
    String? errorMessage,
  }) {
    return VendorState(
      status: status ?? this.status,
      vendors: vendors ?? this.vendors,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, vendors, errorMessage];
}
