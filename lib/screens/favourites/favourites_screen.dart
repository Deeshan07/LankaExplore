
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/database_service.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  FavouritesScreenState createState() => FavouritesScreenState();
}

class FavouritesScreenState extends State<FavouritesScreen> {
  List<Map<String, dynamic>> favourites = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final result = await DatabaseService.instance.getFavorites();

      if (!mounted) return;

      setState(() {
        favourites = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load saved places: $error')),
      );
    }
  }

  Future<void> removeFavorite(String name) async {
    try {
      await DatabaseService.instance.removeFavorite(name);

      if (!mounted) return;

      setState(() {
        favourites.removeWhere(
              (item) => item['name'] == name,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$name removed from Saved Places.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to remove favourite: $error')),
      );
    }
  }

  IconData getCategoryIcon(String category) {
    switch (category) {
      case 'Nature':
        return Icons.landscape;
      case 'Beach':
        return Icons.beach_access;
      case 'Culture':
        return Icons.account_balance;
      case 'Adventure':
        return Icons.kayaking;
      default:
        return Icons.place;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.forestGreen,
      onRefresh: loadFavorites,
      child: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppTheme.forestGreen,
        ),
      )
          : favourites.isEmpty
          ? ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Icon(
            Icons.favorite_border,
            size: 75,
            color: AppTheme.forestGreen,
          ),
          SizedBox(height: 20),
          Center(
            child: Text(
              'No Saved Places Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.forestGreen,
              ),
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 35),
            child: Text(
              'Explore Sri Lanka and tap the heart icon '
                  'to save your favourite destinations here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                height: 1.5,
              ),
            ),
          ),
        ],
      )
          : ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Your Saved Places',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppTheme.forestGreen,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${favourites.length} destinations saved',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 18),
          ...favourites.map((destination) {
            final name = destination['name'] as String;
            final district = destination['district'] as String;
            final category = destination['category'] as String;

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
                  backgroundColor:
                  AppTheme.forestGreen.withValues(alpha: 0.12),
                  child: Icon(
                    getCategoryIcon(category),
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
                  child: Text('$district District • $category'),
                ),
                trailing: IconButton(
                  tooltip: 'Remove from saved places',
                  icon: const Icon(
                    Icons.favorite,
                    color: Colors.red,
                  ),
                  onPressed: () => removeFavorite(name),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

