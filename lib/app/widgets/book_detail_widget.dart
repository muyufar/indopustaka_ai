import 'package:flutter/material.dart';
import '../data/services/book_borrow_service.dart';

class BookDetailWidget extends StatefulWidget {
  final String userId;
  final String schoolId;
  final String bookId;
  final String jenjang;
  final String title;
  final String author;
  final String coverUrl;

  const BookDetailWidget({
    Key? key,
    required this.userId,
    required this.schoolId,
    required this.bookId,
    required this.jenjang,
    required this.title,
    required this.author,
    required this.coverUrl,
  }) : super(key: key);

  @override
  State<BookDetailWidget> createState() => _BookDetailWidgetState();
}

class _BookDetailWidgetState extends State<BookDetailWidget> {
  final BookBorrowService _bookBorrowService = BookBorrowService();
  bool _isLoading = false;
  bool _isBorrowed = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _checkBookStatus();
  }

  Future<void> _checkBookStatus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final status = await _bookBorrowService.getBookDetailStatus(
        userId: widget.userId,
        bookId: widget.bookId,
        schoolId: widget.schoolId,
      );

      setState(() {
        _isBorrowed = status['is_borrowed']['status'] == false;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _borrowBook() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      await _bookBorrowService.borrowBook(
        userId: widget.userId,
        schoolId: widget.schoolId,
        jenjang: widget.jenjang,
        bookId: widget.bookId,
      );

      await _checkBookStatus();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Buku berhasil dipinjam')),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal meminjam buku: $_errorMessage')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Book Cover
        Center(
          child: Image.network(
            widget.coverUrl,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.book, size: 200);
            },
          ),
        ),
        const SizedBox(height: 16),

        // Book Title
        Text(
          widget.title,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),

        // Book Author
        Text(
          widget.author,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 24),

        // Borrow Button
        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else if (_errorMessage.isNotEmpty)
          Center(
            child: Text(
              _errorMessage,
              style: const TextStyle(color: Colors.red),
            ),
          )
        else
          Center(
            child: ElevatedButton(
              onPressed: _isBorrowed ? null : _borrowBook,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: Text(_isBorrowed ? 'Antri Baca' : 'Pinjam'),
            ),
          ),
      ],
    );
  }
}
