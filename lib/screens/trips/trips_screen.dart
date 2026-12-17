
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/database_service.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  List<Map<String, dynamic>> trips = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTrips();
  }

  Future<void> loadTrips() async {
    final data = await DatabaseService.instance.getTrips();

    if (!mounted) return;

    setState(() {
      trips = data;
      isLoading = false;
    });
  }

  String formatDate(String value) {
    final date = DateTime.parse(value);
    return '${date.day}/${date.month}/${date.year}';
  }

  double get totalBudget {
    return trips.fold<double>(
      0,
          (total, trip) => total + (trip['budget'] as num).toDouble(),
    );
  }

  Future<void> openTripForm({Map<String, dynamic>? trip}) async {
    final formKey = GlobalKey<FormState>();

    final titleController =
    TextEditingController(text: trip?['title'] ?? '');
    final destinationController =
    TextEditingController(text: trip?['destination'] ?? '');
    final budgetController = TextEditingController(
      text: trip == null ? '' : trip['budget'].toString(),
    );
    final notesController =
    TextEditingController(text: trip?['notes'] ?? '');

    DateTime startDate = trip == null
        ? DateTime.now()
        : DateTime.parse(trip['startDate']);

    DateTime endDate = trip == null
        ? DateTime.now().add(const Duration(days: 2))
        : DateTime.parse(trip['endDate']);

    String dateText(DateTime date) {
      return '${date.day}/${date.month}/${date.year}';
    }

    Future<void> chooseDate(bool isStart, StateSetter updateDialog) async {
      final selected = await showDatePicker(
        context: context,
        initialDate: isStart ? startDate : endDate,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
      );

      if (selected == null) return;

      updateDialog(() {
        if (isStart) {
          startDate = selected;
          if (endDate.isBefore(startDate)) {
            endDate = startDate;
          }
        } else {
          endDate = selected;
        }
      });
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              backgroundColor: AppTheme.cream,
              title: Text(
                trip == null ? 'Create a Trip' : 'Edit Trip',
                style: const TextStyle(
                  color: AppTheme.forestGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: 'Trip title',
                            hintText: 'Example: My Ella Adventure',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter a trip title';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: destinationController,
                          decoration: const InputDecoration(
                            labelText: 'Destination',
                            hintText: 'Example: Ella',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter a destination';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: budgetController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Budget (LKR)',
                            hintText: 'Example: 25000',
                          ),
                          validator: (value) {
                            final amount = double.tryParse(value ?? '');
                            if (amount == null || amount < 0) {
                              return 'Enter a valid budget';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () =>
                                chooseDate(true, updateDialog),
                            icon: const Icon(Icons.calendar_today),
                            label: Text(
                              'Start: ${dateText(startDate)}',
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () =>
                                chooseDate(false, updateDialog),
                            icon: const Icon(Icons.event),
                            label: Text(
                              'End: ${dateText(endDate)}',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Notes (optional)',
                            hintText: 'Add some details about your trip',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.forestGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    if (endDate.isBefore(startDate)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('End date cannot be before start date'),
                        ),
                      );
                      return;
                    }

                    final tripData = {
                      'title': titleController.text.trim(),
                      'destination': destinationController.text.trim(),
                      'startDate': startDate.toIso8601String(),
                      'endDate': endDate.toIso8601String(),
                      'budget': double.parse(budgetController.text.trim()),
                      'notes': notesController.text.trim(),
                    };

                    if (trip == null) {
                      await DatabaseService.instance.addTrip(tripData);
                    } else {
                      await DatabaseService.instance.updateTrip(
                        trip['id'] as int,
                        tripData,
                      );
                    }

                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);

                    await loadTrips();

                    if (!mounted) return;
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          trip == null
                              ? 'Trip created successfully'
                              : 'Trip updated successfully',
                        ),
                      ),
                    );
                  },
                  child: Text(trip == null ? 'Save Trip' : 'Update Trip'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    destinationController.dispose();
    budgetController.dispose();
    notesController.dispose();
  }

  Future<void> confirmDelete(Map<String, dynamic> trip) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Trip?'),
          content: Text(
            'Are you sure you want to delete "${trip['title']}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await DatabaseService.instance.deleteTrip(trip['id'] as int);
      await loadTrips();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: loadTrips,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Your Adventures',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppTheme.forestGreen,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Plan and manage your Sri Lankan journeys.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.forestGreen,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.white,
                    size: 35,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total planned budget',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'LKR ${totalBudget.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${trips.length} trips',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Trips',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkText,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => openTripForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Trip'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.forestGreen,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            if (trips.isEmpty)
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.luggage_outlined,
                      size: 55,
                      color: AppTheme.forestGreen,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No trips planned yet',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tap Add Trip to plan your next adventure.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            else
              ...trips.map((trip) {
                return Card(
                  color: Colors.white,
                  elevation: 1,
                  margin: const EdgeInsets.only(bottom: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFFE1F0E7),
                              child: Icon(
                                Icons.flight_takeoff,
                                color: AppTheme.forestGreen,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trip['title'],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.forestGreen,
                                    ),
                                  ),
                                  Text(
                                    trip['destination'],
                                    style: const TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  openTripForm(trip: trip);
                                } else if (value == 'delete') {
                                  confirmDelete(trip);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 25),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              size: 17,
                              color: AppTheme.forestGreen,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                '${formatDate(trip['startDate'])} – ${formatDate(trip['endDate'])}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.account_balance_wallet,
                              size: 17,
                              color: AppTheme.forestGreen,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'LKR ${(trip['budget'] as num).toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if ((trip['notes'] as String).isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            trip['notes'],
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

