import 'package:flutter/material.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  final List<String> categoryList = const [
    "All",
    "Food",
    "Transport",
    "Shopping",
    "Bills",
    "Entertainment",
    "Others",
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: categoryList.map((category) {
          return ChoiceChip(
            label: Text(category),

            // Highlight the selected chip
            selected: category == selectedCategory,

            // Notify HomeScreen
            onSelected: (selected) {
              onCategorySelected(category);
            },
          );
        }).toList(),
      ),
    );
  }
}