import 'package:equatable/equatable.dart';
import 'package:streetbite/data/models/vendor_model.dart';

abstract class VendorEvent extends Equatable {
  const VendorEvent();

  @override
  List<Object> get props => [];
}

class VendorLoadNearby extends VendorEvent {
  final double latitude;
  final double longitude;
  final double radius;

  const VendorLoadNearby({required this.latitude, required this.longitude, this.radius = 5000});

  @override
  List<Object> get props => [latitude, longitude, radius];
}

class VendorSearch extends VendorEvent {
  final String query;

  const VendorSearch(this.query);

  @override
  List<Object> get props => [query];
}
