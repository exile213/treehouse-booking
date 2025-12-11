import 'package:flutter/material.dart';
import '../models/treehouse_model.dart';
import '../models/booking_model.dart';
import '../models/cart_item_model.dart';
import '../services/firestore_service.dart';
import '../services/cart_service.dart';
import '../widgets/date_time_picker.dart';
import '../utils/app_colors.dart';

class BookingScreen extends StatefulWidget {
  final TreehouseModel treehouse;
  final String userId;
  final List<CartItemModel>? cartItems;

  const BookingScreen({
    super.key,
    required this.treehouse,
    required this.userId,
    this.cartItems,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  final _cartService = CartService();

  DateTime? _checkIn;
  DateTime? _checkOut;
  int _guests = 1;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _guests = widget.treehouse.capacity;
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_checkIn == null || _checkOut == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select check-in and check-out dates'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_checkOut!.isBefore(_checkIn!) || _checkOut!.isAtSameMomentAs(_checkIn!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check-out date must be after check-in date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final nights = _checkOut!.difference(_checkIn!).inDays;
      final totalPrice = widget.treehouse.price * nights * (widget.cartItems?.length ?? 1);

      final booking = BookingModel(
        userId: widget.userId,
        treehouseId: widget.treehouse.id!,
        treehouseName: widget.treehouse.name,
        checkIn: _checkIn!,
        checkOut: _checkOut!,
        guests: _guests,
        totalPrice: totalPrice,
        status: 'pending',
      );

      await _firestoreService.createBooking(booking);

      // Clear cart if booking from cart
      if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
        await _cartService.clearCart(widget.userId);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
        Navigator.of(context).pop(); // Pop back to treehouse list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nights = _checkIn != null && _checkOut != null
        ? _checkOut!.difference(_checkIn!).inDays
        : 0;
    final totalPrice = widget.treehouse.price * nights * (widget.cartItems?.length ?? 1);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Book Treehouse'),
        backgroundColor: AppColors.lightPurple,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.treehouse.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${widget.treehouse.price.toStringAsFixed(2)} per night',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.green,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              DatePickerWidget(
                label: 'Check-in Date',
                initialDate: _checkIn,
                firstDate: DateTime.now(),
                onDateSelected: (date) {
                  setState(() {
                    _checkIn = date;
                    if (_checkOut != null && _checkOut!.isBefore(date.add(const Duration(days: 1)))) {
                      _checkOut = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              DatePickerWidget(
                label: 'Check-out Date',
                initialDate: _checkOut,
                firstDate: _checkIn?.add(const Duration(days: 1)) ?? DateTime.now().add(const Duration(days: 1)),
                onDateSelected: (date) {
                  setState(() {
                    _checkOut = date;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _guests.toString(),
                decoration: const InputDecoration(
                  labelText: 'Number of Guests',
                  prefixIcon: Icon(Icons.people),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    _guests = int.tryParse(value) ?? 1;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter number of guests';
                  }
                  final guests = int.tryParse(value);
                  if (guests == null || guests <= 0) {
                    return 'Please enter a valid number';
                  }
                  if (guests > widget.treehouse.capacity) {
                    return 'Maximum capacity is ${widget.treehouse.capacity}';
                  }
                  return null;
                },
              ),
              if (nights > 0) ...[
                const SizedBox(height: 24),
                Card(
                  color: AppColors.lightPurple.withOpacity(0.3),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Nights:'),
                            Text('$nights'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Price per night:'),
                            Text('\$${widget.treehouse.price.toStringAsFixed(2)}'),
                          ],
                        ),
                        if (widget.cartItems != null && widget.cartItems!.length > 1) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Items:'),
                              Text('${widget.cartItems!.length}'),
                            ],
                          ),
                        ],
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total:',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '\$${totalPrice.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Confirm Booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

