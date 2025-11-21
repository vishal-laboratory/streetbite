import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:streetbite/data/models/vendor_model.dart';
import 'package:streetbite/logic/auth/auth_bloc.dart';
import 'package:streetbite/logic/auth/auth_event.dart';
import 'package:streetbite/logic/vendor/vendor_bloc.dart';
import 'package:streetbite/logic/vendor/vendor_event.dart';
import 'package:streetbite/logic/vendor/vendor_state.dart';
import 'package:streetbite/pages/vendor_details_screen.dart';
import 'package:geolocator/geolocator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNearbyVendors();
  }

  Future<void> _loadNearbyVendors() async {
    // Request permission and get location
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition();
    if (mounted) {
      context.read<VendorBloc>().add(
            VendorLoadNearby(
              latitude: position.latitude,
              longitude: position.longitude,
            ),
          );
    }
  }

  void _onSearchChanged(String query) {
     if (query.isEmpty) {
       _loadNearbyVendors();
     } else {
       context.read<VendorBloc>().add(VendorSearch(query));
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("StreetBite"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: "Search for vendors...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: BlocBuilder<VendorBloc, VendorState>(
              builder: (context, state) {
                if (state.status == VendorStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state.status == VendorStatus.failure) {
                  return Center(child: Text("Error: ${state.errorMessage}"));
                } else if (state.status == VendorStatus.success) {
                  if (state.vendors.isEmpty) {
                    return const Center(child: Text("No vendors found."));
                  }
                  return ListView.builder(
                    itemCount: state.vendors.length,
                    itemBuilder: (context, index) {
                      final vendor = state.vendors[index];
                      return VendorCard(vendor: vendor);
                    },
                  );
                } else {
                  return const Center(child: Text("Finding vendors nearby..."));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class VendorCard extends StatelessWidget {
  final VendorModel vendor;

  const VendorCard({super.key, required this.vendor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        leading: vendor.imageUrl != null
            ? Image.network(vendor.imageUrl!, width: 50, height: 50, fit: BoxFit.cover)
            : const Icon(Icons.store, size: 50),
        title: Text(vendor.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(vendor.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (vendor.distance != null)
              Text("${(vendor.distance! / 1000).toStringAsFixed(2)} km away",
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VendorDetailsScreen(vendor: vendor),
            ),
          );
        },
      ),
    );
  }
}
