import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:streetbite/data/models/review_model.dart';
import 'package:streetbite/data/models/vendor_model.dart';
import 'package:streetbite/data/repositories/vendor_repository.dart';

class VendorDetailsScreen extends StatefulWidget {
  final VendorModel vendor;

  const VendorDetailsScreen({super.key, required this.vendor});

  @override
  State<VendorDetailsScreen> createState() => _VendorDetailsScreenState();
}

class _VendorDetailsScreenState extends State<VendorDetailsScreen> {
  List<ReviewModel> _reviews = [];
  bool _isLoadingReviews = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      final reviews = await context.read<VendorRepository>().getVendorReviews(widget.vendor.id);
      setState(() {
        _reviews = reviews;
        _isLoadingReviews = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error loading reviews: $e")));
        setState(() {
          _isLoadingReviews = false;
        });
      }
    }
  }

  void _showAddReviewDialog() {
    final _ratingController = TextEditingController();
    final _commentController = TextEditingController();
    double _rating = 5;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Review"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               DropdownButton<double>(
                value: _rating,
                items: [1, 2, 3, 4, 5].map((e) => DropdownMenuItem(value: e.toDouble(), child: Text(e.toString()))).toList(),
                onChanged: (val) {
                  if (val != null) {
                    // Ideally use statefulbuilder for dialog state, but simplifying for now
                    _rating = val;
                  }
                },
              ),
              TextField(
                controller: _commentController,
                decoration: const InputDecoration(labelText: "Comment"),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await context.read<VendorRepository>().addReview(
                    widget.vendor.id,
                    _rating.toInt(), // Assuming int rating in SRS
                    _commentController.text
                  );
                  Navigator.pop(context);
                  _loadReviews();
                } catch(e) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to add review: $e")));
                }
              },
              child: const Text("Submit"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.vendor.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             if (widget.vendor.imageUrl != null)
              Image.network(
                widget.vendor.imageUrl!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(height: 200, color: Colors.grey[300], child: const Icon(Icons.store, size: 50)),
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.vendor.name, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(widget.vendor.description),
                  const SizedBox(height: 8),
                  Text("Category: ${widget.vendor.category ?? 'N/A'}"),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       Text("Reviews", style: Theme.of(context).textTheme.titleMedium),
                       ElevatedButton(onPressed: _showAddReviewDialog, child: const Text("Add Review"))
                    ],
                  ),
                  const Divider(),
                  if (_isLoadingReviews)
                    const Center(child: CircularProgressIndicator())
                  else if (_reviews.isEmpty)
                    const Text("No reviews yet.")
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _reviews.length,
                      itemBuilder: (context, index) {
                        final review = _reviews[index];
                        return ListTile(
                          leading: CircleAvatar(child: Text(review.rating.toString())),
                          title: Text(review.comment ?? ""),
                          subtitle: Text(review.timestamp.toString().split(' ')[0]),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
