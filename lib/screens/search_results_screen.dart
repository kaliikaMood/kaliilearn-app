import 'package:flutter/material.dart';
import '../components/kl_colors.dart';
import '../components/kl_card.dart';
import '../components/kl_button.dart';
import '../widgets/kl_app_bar.dart';

class SearchResultsScreen extends StatelessWidget {
  final List<Map<String, String>> results;
  final String query;

  const SearchResultsScreen({
    super.key,
    required this.results,
    required this.query,
  });

  Widget buildCard(BuildContext context, Map<String, String> item) {
    return Container(
      width: 180,
      height: 180,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: KLColors.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: KLCard(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // Removed navigation to DiscussionScreen
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] ?? '',
                  style: TextStyle(
                    color: KLColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Text(
                  item['description'] ?? '',
                  style: TextStyle(
                    color: KLColors.text,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                if ((item['date'] ?? '').isNotEmpty)
                  Text(
                    item['date'] ?? '',
                    style: TextStyle(
                      color: KLColors.muted,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KLColors.background,
      appBar: const KLAppBar(title: 'Search Results'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: results.isEmpty
            ? const Center(
                child: Text(
                  'No results found.',
                  style: TextStyle(fontSize: 18),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Found ${results.length} result${results.length != 1 ? 's' : ''} for "$query"',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: results.length,
                      itemBuilder: (context, index) =>
                          buildCard(context, results[index]),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: KLButton(
                      label: "Back",
                      onPressed: () => Navigator.pop(context),
                      isSecondary: true,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
