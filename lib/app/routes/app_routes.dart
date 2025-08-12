part of 'app_pages.dart';

abstract class Routes {
  Routes._();

  static const SPLASH = _Paths.SPLASH;
  static const HOME = _Paths.HOME;
  static const LOGIN = _Paths.LOGIN;
  static const LIBRARY = _Paths.LIBRARY;
  static const MARKET = _Paths.MARKET;
  static const SEARCH = _Paths.SEARCH;
  static const BOOK_DETAIL = _Paths.BOOK_DETAIL;
  static const PROFILE_EDIT = _Paths.PROFILE_EDIT;
  static const ALL_CATEGORIES = _Paths.ALL_CATEGORIES;
  static const ALL_NEWEST_BOOKS = _Paths.ALL_NEWEST_BOOKS;
  static const CATEGORY_BOOKS = _Paths.CATEGORY_BOOKS;
  static const BOOKMARK = _Paths.BOOKMARK;
}

abstract class _Paths {
  _Paths._();

  static const SPLASH = '/splash';
  static const HOME = '/home';
  static const LOGIN = '/login';
  static const LIBRARY = '/library';
  static const MARKET = '/market';
  static const SEARCH = '/search';
  static const BOOK_DETAIL = '/book-detail';
  static const PROFILE_EDIT = '/profile-edit';
  static const ALL_CATEGORIES = '/all-categories';
  static const ALL_NEWEST_BOOKS = '/all-newest-books';
  static const CATEGORY_BOOKS = '/category-books';
  static const BOOKMARK = '/book/bookmark';
}
