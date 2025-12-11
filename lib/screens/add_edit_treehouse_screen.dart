import 'package:flutter/material.dart';
import '../models/treehouse_model.dart';
import '../services/realtime_db_service.dart';
import '../services/firestore_service.dart';
import '../utils/app_colors.dart';

class AddEditTreehouseScreen extends StatefulWidget {
  final TreehouseModel? treehouse;
  final bool isRealtimeDb;

  const AddEditTreehouseScreen({
    super.key,
    this.treehouse,
    this.isRealtimeDb = false,
  });

  @override
  State<AddEditTreehouseScreen> createState() => _AddEditTreehouseScreenState();
}

class _AddEditTreehouseScreenState extends State<AddEditTreehouseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _capacityController = TextEditingController();
  final _amenitiesController = TextEditingController();
  final _realtimeDb = RealtimeDatabaseService();
  final _firestoreService = FirestoreService();

  bool _isLoading = false;
  bool _available = true;
  bool _saveToRealtimeDb = true;
  bool _saveToFirestore = true;

  @override
  void initState() {
    super.initState();
    if (widget.treehouse != null) {
      _nameController.text = widget.treehouse!.name;
      _descriptionController.text = widget.treehouse!.description;
      _priceController.text = widget.treehouse!.price.toString();
      _capacityController.text = widget.treehouse!.capacity.toString();
      _amenitiesController.text = widget.treehouse!.amenities.join(', ');
      _available = widget.treehouse!.available;
      _saveToRealtimeDb = widget.isRealtimeDb;
      _saveToFirestore = !widget.isRealtimeDb;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _capacityController.dispose();
    _amenitiesController.dispose();
    super.dispose();
  }

  Future<void> _saveTreehouse() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_saveToRealtimeDb && !_saveToFirestore) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one database'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final amenities = _amenitiesController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final treehouse = TreehouseModel(
        id: widget.treehouse?.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        capacity: int.parse(_capacityController.text),
        amenities: amenities,
        images: widget.treehouse?.images ?? [],
        available: _available,
        createdAt: widget.treehouse?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.treehouse == null) {
        // Create new treehouse
        if (_saveToRealtimeDb) {
          await _realtimeDb.createTreehouse(treehouse);
        }
        if (_saveToFirestore) {
          await _firestoreService.createTreehouse(treehouse);
        }
      } else {
        // Update existing treehouse
        if (_saveToRealtimeDb && widget.isRealtimeDb) {
          await _realtimeDb.updateTreehouse(widget.treehouse!.id!, treehouse);
        }
        if (_saveToFirestore && !widget.isRealtimeDb) {
          await _firestoreService.updateTreehouse(
              widget.treehouse!.id!, treehouse);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                widget.treehouse == null
                    ? 'Treehouse created successfully'
                    : 'Treehouse updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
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
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(widget.treehouse == null
            ? 'Add Treehouse'
            : 'Edit Treehouse'),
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
              if (widget.treehouse == null) ...[
                const Text(
                  'Save to:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  title: const Text('Realtime Database'),
                  value: _saveToRealtimeDb,
                  onChanged: (value) {
                    setState(() {
                      _saveToRealtimeDb = value ?? true;
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Firestore'),
                  value: _saveToFirestore,
                  onChanged: (value) {
                    setState(() {
                      _saveToFirestore = value ?? true;
                    });
                  },
                ),
                const Divider(),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.home),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter treehouse name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(
                        labelText: 'Price per night',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter price';
                        }
                        if (double.tryParse(value) == null ||
                            double.parse(value) <= 0) {
                          return 'Please enter a valid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _capacityController,
                      decoration: const InputDecoration(
                        labelText: 'Capacity',
                        prefixIcon: Icon(Icons.people),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter capacity';
                        }
                        if (int.tryParse(value) == null ||
                            int.parse(value) <= 0) {
                          return 'Please enter a valid capacity';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amenitiesController,
                decoration: const InputDecoration(
                  labelText: 'Amenities (comma-separated)',
                  prefixIcon: Icon(Icons.star),
                  border: OutlineInputBorder(),
                  hintText: 'WiFi, Pool, Kitchen, etc.',
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Available'),
                subtitle: const Text('Is this treehouse available for booking?'),
                value: _available,
                onChanged: (value) {
                  setState(() {
                    _available = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveTreehouse,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(widget.treehouse == null ? 'Create' : 'Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




