import 'package:flutter/material.dart';
import '../components/kl_colors.dart';
import '../services/search_service.dart';
import '../screens/search_results_screen.dart';

class KLAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;

  const KLAppBar({super.key, required this.title});

  @override
  State<KLAppBar> createState() => _KLAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _KLAppBarState extends State<KLAppBar> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  void _startSearch() {
    setState(() {
      _isSearching = true;
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
  }

  void _onSearchSubmitted(String query) async {
    if (query.isNotEmpty) {
      try {
        final results = await SearchService.search(query);
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SearchResultsScreen(results: results, query: query),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: $e')),
        );
      }
      _stopSearch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: KLColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search...',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                filled: true,
                fillColor: KLColors.secondary,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              style: const TextStyle(color: Colors.black, fontSize: 18),
              textInputAction: TextInputAction.search,
              onSubmitted: _onSearchSubmitted,
            )
          : Text(widget.title),
      actions: [
        _isSearching
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _stopSearch,
              )
            : IconButton(
                icon: const Icon(Icons.search),
                onPressed: _startSearch,
              ),
      ],
    );
  }
}
