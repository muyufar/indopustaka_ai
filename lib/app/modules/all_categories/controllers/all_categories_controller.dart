import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/category_model.dart';
import '../../../data/services/book_service.dart';

class AllCategoriesController extends GetxController {
  final BookService _bookService = Get.find<BookService>();
  BookService get bookService => _bookService;

  RxList<CategoryModel> get categories => _bookService.allCategories;
  RxBool isLoading = false.obs;

  // List of icons that we'll randomly assign to categories
  final List<IconData> categoryIcons = [
    Icons.menu_book,
    Icons.laptop,
    Icons.science,
    Icons.history,
    Icons.calculate,
    Icons.psychology,
    Icons.architecture,
    Icons.agriculture,
    Icons.health_and_safety,
    Icons.spa,
    Icons.eco,
    Icons.bubble_chart,
    Icons.school,
    Icons.biotech,
    Icons.local_library,
    Icons.color_lens,
    Icons.music_note,
    Icons.sports_soccer,
    Icons.public,
    Icons.psychology_alt,
    Icons.format_quote,
    Icons.business,
    Icons.code,
    Icons.functions,
  ];

  // List of background colors
  final List<Color> categoryColors = [
    Colors.blue[100]!,
    Colors.green[100]!,
    Colors.orange[100]!,
    Colors.purple[100]!,
    Colors.pink[100]!,
    Colors.teal[100]!,
    Colors.amber[100]!,
    Colors.indigo[100]!,
    Colors.lime[100]!,
    Colors.brown[100]!,
    Colors.cyan[100]!,
    Colors.deepOrange[100]!,
  ];

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    await _bookService.getAllCategories();
    isLoading.value = false;
  }

  // Get icon based on category name
  IconData getCategoryIcon(String categoryName, int index) {
    // Deterministically assign an icon based on category name or index
    int nameValue = 0;
    if (categoryName.isNotEmpty) {
      nameValue = categoryName.codeUnitAt(0);
    }
    return categoryIcons[nameValue % categoryIcons.length];
  }

  // Get color based on index
  Color getCategoryColor(int index) {
    return categoryColors[index % categoryColors.length];
  }
}
