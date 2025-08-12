import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:indopustaka_ai/models/buku.dart';
import 'package:indopustaka_ai/pages/pdf_viewer_page.dart';

class DetailBukuPage extends StatelessWidget {
  final Buku buku;

  const DetailBukuPage({
    Key? key,
    required this.buku,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(buku.judul),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (buku.pdfUrl != null && buku.pdfUrl!.isNotEmpty)
                    ElevatedButton.icon(
                      onPressed: () {
                        // Debug print untuk melihat URL PDF
                        print('=== PDF Viewer Debug Log ===');
                        print('Original PDF URL from buku: ${buku.pdfUrl}');

                        // Pastikan URL PDF valid
                        final pdfUrl = buku.pdfUrl ?? '';
                        print('PDF URL after null check: $pdfUrl');

                        if (pdfUrl.isNotEmpty) {
                          try {
                            // Kirim URL PDF langsung sebagai argumen
                            Get.toNamed('/pdf-viewer', arguments: pdfUrl);
                            print('Navigation completed');
                          } catch (e, stackTrace) {
                            print('Error navigating to PDF viewer: $e');
                            print('Stack trace: $stackTrace');
                            Get.snackbar(
                              'Error',
                              'Gagal membuka PDF',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                          }
                        } else {
                          print('PDF URL is empty');
                        }
                        print('=== End Debug Log ===');
                      },
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('Baca PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
