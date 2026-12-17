
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController searchController =
  TextEditingController();

  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Nature',
    'Beach',
    'Culture',
    'Adventure',
  ];

  final List<Map<String, dynamic>> destinations = [
    {
      'name': 'Sigiriya Rock Fortress',
      'district': 'Matale',
      'category': 'Culture',
      'description':
      'Explore the ancient rock fortress and its remarkable history.',
      'icon': Icons.account_balance,
    },
    {
      'name': 'Ella',
      'district': 'Badulla',
      'category': 'Nature',
      'description':
      'Enjoy beautiful mountain views, waterfalls and scenic railway journeys.',
      'icon': Icons.landscape,
    },
    {
      'name': 'Galle Fort',
      'district': 'Galle',
      'category': 'Culture',
      'description':
      'Discover the historic Dutch fort and its charming streets.',
      'icon': Icons.castle,
    },
    {
      'name': 'Mirissa',
      'district': 'Matara',
      'category': 'Beach',
      'description':
      'Relax on beautiful beaches and enjoy coastal activities.',
      'icon': Icons.beach_access,
    },
    {
      'name': 'Horton Plains',
      'district': 'Nuwara Eliya',
      'category': 'Nature',
      'description':
      'Discover scenic grasslands and the famous Worlds End viewpoint.',
      'icon': Icons.park,
    },
    {
      'name': 'Kitulgala',
      'district': 'Kegalle',
      'category': 'Adventure',
      'description':
      'Experience white-water rafting and outdoor adventures.',
      'icon': Icons.kayaking,
    },
    {
      'name': 'Kandy',
      'district': 'Kandy',
      'category': 'Culture',
      'description':
      'Visit the Temple of the Sacred Tooth Relic and explore the city.',
      'icon': Icons.temple_buddhist,
    },
    {
      'name': 'Unawatuna',
      'district': 'Galle',
      'category': 'Beach',
      'description':
      'Enjoy a relaxing coastal destination with beautiful beaches.',
      'icon': Icons.waves,
    },
  ];

  List<Map<String, dynamic>> get filteredDestinations {
    return destinations.where((destination) {
      final query = searchController.text.toLowerCase();

      final matchesSearch =
          destination['name'].toString().toLowerCase().contains(query) ||
              destination['district'].toString().toLowerCase().contains(query);

      final matchesCategory = selectedCategory == 'All' ||
          destination['category'] == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void showDestinationDetails(Map<String, dynamic> destination) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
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
                destination['icon'] as IconData,
                size: 65,
                color: AppTheme.forestGreen,
              ),
              const SizedBox(height: 18),
              Text(
                destination['name'],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.forestGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${destination['district']} District',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                destination['description'],
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppTheme.darkText,
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.forestGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Close'),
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
    final results = filteredDestinations;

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

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '${results.length} destinations found',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.darkText,
            ),
          ),
        ),

        const SizedBox(height: 8),

        Expanded(
          child: results.isEmpty
              ? const Center(
            child: Text('No destinations found.'),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final destination = results[index];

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
                      destination['icon'] as IconData,
                      color: AppTheme.forestGreen,
                    ),
                  ),
                  title: Text(
                    destination['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkText,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${destination['district']} District • ${destination['category']}',
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppTheme.forestGreen,
                  ),
                  onTap: () {
                    showDestinationDetails(destination);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

