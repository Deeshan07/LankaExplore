
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/destination.dart';
import '../../providers/destination_provider.dart';
import '../../services/database_service.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';
  final Set<String> favoriteNames = {};
  bool isLoadingFavorites = true;

  final List<String> categories = [
    'All',
    'Nature',
    'Beach',
    'Culture',
    'Adventure',
  ];

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final favorites = await DatabaseService.instance.getFavorites();

      if (!mounted) return;

      setState(() {
        favoriteNames
          ..clear()
          ..addAll(
            favorites.map((favorite) => favorite['name'] as String),
          );
        isLoadingFavorites = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingFavorites = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to load favourites: $error')),
        );
      });
    }
  }

  Future<void> toggleFavorite(Destination destination) async {
    final name = destination.name;
    final wasFavorite = favoriteNames.contains(name);

    try {
      if (wasFavorite) {
        await DatabaseService.instance.removeFavorite(name);
      } else {
        await DatabaseService.instance.addFavorite({
          'name': destination.name,
          'district': destination.district,
          'category': destination.category,
          'description': destination.description,
        });
      }

      if (!mounted) return;

      setState(() {
        if (wasFavorite) {
          favoriteNames.remove(name);
        } else {
          favoriteNames.add(name);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasFavorite
                ? '$name removed from Saved Places'
                : '$name added to Saved Places',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update favourite: $error'),
        ),
      );
    }
  }

  IconData getDestinationIcon(String iconKey) {
    switch (iconKey) {
      case 'account_balance':
        return Icons.account_balance;
      case 'landscape':
        return Icons.landscape;
      case 'castle':
        return Icons.castle;
      case 'beach_access':
        return Icons.beach_access;
      case 'park':
        return Icons.park;
      case 'kayaking':
        return Icons.kayaking;
      case 'temple_buddhist':
        return Icons.temple_buddhist;
      case 'waves':
        return Icons.waves;
      default:
        return Icons.place;
    }
  }

  List<Destination> filterDestinations(List<Destination> destinations) {
    final query = searchController.text.toLowerCase();

    return destinations.where((destination) {
      final matchesSearch =
          destination.name.toLowerCase().contains(query) ||
              destination.district.toLowerCase().contains(query);

      final matchesCategory = selectedCategory == 'All' ||
          destination.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void showDestinationDetails(Destination destination) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (sheetContext) {
        final name = destination.name;

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Icon(
                getDestinationIcon(destination.iconKey),
                size: 65,
                color: AppTheme.forestGreen,
              ),
              const SizedBox(height: 18),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.forestGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${destination.district} District',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                destination.description,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppTheme.darkText,
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.forestGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    await toggleFavorite(destination);
                  },
                  icon: Icon(
                    favoriteNames.contains(name)
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                  label: Text(
                    favoriteNames.contains(name)
                        ? 'Remove from Saved Places'
                        : 'Save to Favourites',
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinationState = ref.watch(destinationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explore Sri Lanka',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.forestGreen,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Find your next favourite destination.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search places or districts...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      searchController.clear();
                      setState(() {});
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final selected = selectedCategory == category;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  selectedColor: AppTheme.forestGreen,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppTheme.darkText,
                  ),
                  onSelected: (_) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: destinationState.when(
            loading: () => const Center(
              child: CircularProgressIndicator(
                color: AppTheme.forestGreen,
              ),
            ),
            error: (error, stackTrace) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off,
                      size: 45,
                      color: AppTheme.forestGreen,
                    ),
                    const SizedBox(height: 12),
                    const Text('Unable to load destinations.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        ref
                            .read(destinationsProvider.notifier)
                            .refreshDestinations();
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
            data: (destinations) {
              final results = filterDestinations(destinations);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${results.length} destinations found',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: isLoadingFavorites
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.forestGreen,
                      ),
                    )
                        : results.isEmpty
                        ? const Center(
                      child: Text('No destinations found.'),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.all(15),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final destination = results[index];
                        final name = destination.name;
                        final isFavorite =
                        favoriteNames.contains(name);

                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: CircleAvatar(
                              radius: 27,
                              backgroundColor: AppTheme.forestGreen
                                  .withValues(alpha: 0.12),
                              child: Icon(
                                getDestinationIcon(
                                  destination.iconKey,
                                ),
                                color: AppTheme.forestGreen,
                              ),
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkText,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                '${destination.district} District • ${destination.category}',
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: isFavorite
                                  ? 'Remove from favourites'
                                  : 'Save to favourites',
                              icon: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isFavorite
                                    ? Colors.red
                                    : AppTheme.forestGreen,
                              ),
                              onPressed: () =>
                                  toggleFavorite(destination),
                            ),
                            onTap: () =>
                                showDestinationDetails(destination),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
