import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RateDrink extends StatefulWidget {
  final String itemName;
  final String itemImage;
  final int? orderId; // optional: link to specific order if needed

  const RateDrink({
    super.key,
    this.itemName = "Cappuccino",
    this.itemImage = "assets/products/espresso.jpg",
    this.orderId,
  });

  @override
  State<RateDrink> createState() => _RateDrinkState();
}

class _RateDrinkState extends State<RateDrink> {
  int _rating = 0;
  final TextEditingController _commentController = TextEditingController();
  bool isSubmitting = false;

  final supabase = Supabase.instance.client;

  Future<void> _submitRating(BuildContext context) async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a star rating first!")),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      // 🚀 MODERN SUPABASE INSERT SYNTAX:
      // Use .insert() without .execute() and rely on Dart's try-catch for errors.
      await supabase.from('ratings').insert({
        'item_name': widget.itemName,
        'rating': _rating,
        'comment': _commentController.text.trim(), // Trim comment text
        // Note: Supabase will often set 'created_at' automatically if it's a default timestamp column.
        // It's often safer to let the database handle timestamps, but keeping it if required.
        'created_at': DateTime.now().toIso8601String(), 
        // Only include order_id if it's not null.
        if (widget.orderId != null) 'order_id': widget.orderId, 
        // You should also include 'user_id' here if the table is protected by RLS
        // 'user_id': supabase.auth.currentUser?.id, 
      });

      // Reset loading state upon success
      setState(() => isSubmitting = false);

      // Show success dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.black87,
          title: const Text('Rating Submitted! 🎉', style: TextStyle(color: Color(0xFFD4A056))),
          content: Text(
            'Thank you for rating your ${widget.itemName} $_rating stars!',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4A056)),
              onPressed: () {
                Navigator.of(context).pop(); // close dialog
                Navigator.of(context).pop(); // go back to previous screen
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } on PostgrestException catch (e) {
      // Handle Supabase/Postgres errors (e.g., RLS, foreign key violations)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Database Error: ${e.message}')),
      );
      setState(() => isSubmitting = false);
    } catch (e) {
      // Handle other exceptions
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An unexpected error occurred: $e')),
      );
      setState(() => isSubmitting = false);
    }
  }

  Widget _buildRatingBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        return IconButton(
          icon: Icon(
            index < _rating ? Icons.star_rate_rounded : Icons.star_border_rounded,
            size: 48,
            color: const Color(0xFFD4A056),
          ),
          onPressed: () {
            setState(() => _rating = starValue);
          },
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rate Your Drink"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background/yes.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black87, BlendMode.darken),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 100),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  widget.itemImage,
                  height: 150,
                  width: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.local_cafe, size: 100, color: Color(0xFFD4A056)),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                "How was this drink?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, color: Colors.white70),
              ),
              Text(
                widget.itemName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFD4A056)),
              ),
              const SizedBox(height: 40),
              _buildRatingBar(),
              const SizedBox(height: 10),
              Text(
                _rating == 0 ? "Tap a star to rate" : "Selected Rating: $_rating / 5",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _commentController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Add a comment (optional)",
                  hintStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: Colors.black54,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  labelText: 'Your Feedback',
                  labelStyle: const TextStyle(color: Color(0xFFD4A056)),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4A056),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: isSubmitting ? null : () => _submitRating(context),
                  child: isSubmitting
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text("Submit Rating", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}