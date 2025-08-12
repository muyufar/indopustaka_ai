import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/category_card.dart';
import '../controllers/all_categories_controller.dart';

class AllCategoriesView extends GetView<AllCategoriesController> {
  const AllCategoriesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFF), Color(0xFFE3E9F9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            AppBar(
              title: const Text(
                'Semua Kategori',
                style: TextStyle(color: AppTheme.textDark),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                icon:
                    const Icon(Icons.arrow_back_ios, color: AppTheme.textDark),
                onPressed: () => Get.back(),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final categories = controller.categories;

                if (categories.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Tidak ada kategori tersedia',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: controller.loadCategories,
                          child: const Text('Muat Ulang'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.loadCategories,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Text(
                          'Ditemukan ${categories.length} kategori',
                          style: AppTheme.bodyMedium,
                        ),
                      ),
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.85,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            final icon = controller.getCategoryIcon(
                                category.namaKategori, index);
                            final color = controller.getCategoryColor(index);

                            return CategoryCard(
                              category: category,
                              backgroundColor: color,
                              icon: icon,
                              elevation: 6,
                              borderRadius: 18,
                              onTap: () {
                                final jenjang = controller
                                        .bookService
                                        .authService
                                        .school
                                        .value
                                        ?.jenjangSekolah ??
                                    '';
                                Get.toNamed(
                                  '/category-books',
                                  arguments: {
                                    'jenjang': jenjang,
                                    'category':
                                        category.kategoriAvailable.toString(),
                                    'categoryName': category.namaKategori,
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
