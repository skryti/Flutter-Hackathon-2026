import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Phase 2 Reading Companion endpoints (authenticated stubs).
class BookEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  UuidValue _requireAuthUserId(Session session) {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw WordLookupException(
        code: 'forbidden',
        message: 'Authentication required.',
        retryable: false,
      );
    }
    return UuidValue.fromString(authInfo.userIdentifier);
  }

  /// Creates a new book entry scoped to the authenticated caller.
  Future<Book> createBook(
    Session session,
    String title, {
    String? author,
  }) async {
    final authUserId = _requireAuthUserId(session);
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw WordLookupException(
        code: 'invalid_input',
        message: 'Book title is required.',
        retryable: false,
      );
    }

    final trimmedAuthor = author?.trim();
    final cleanAuthor = (trimmedAuthor == null || trimmedAuthor.isEmpty)
        ? null
        : trimmedAuthor;

    return Book.db.insertRow(
      session,
      Book(
        authUserId: authUserId,
        title: trimmedTitle,
        author: cleanAuthor,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Lists all books owned by the authenticated caller.
  Future<List<Book>> listBooks(Session session) async {
    final authUserId = _requireAuthUserId(session);
    return Book.db.find(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
  }

  /// Idempotently attaches [wordEntryId] to [bookId] after verifying
  /// book ownership and word existence.
  Future<BookWord> attachWordToBook(
    Session session,
    int bookId,
    int wordEntryId, {
    int? pageNumber,
    String? contextSnippet,
  }) async {
    final authUserId = _requireAuthUserId(session);

    final book = await Book.db.findById(session, bookId);
    if (book == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Book not found.',
        retryable: false,
      );
    }
    if (book.authUserId != authUserId) {
      throw WordLookupException(
        code: 'forbidden',
        message: 'You do not have permission to modify this book.',
        retryable: false,
      );
    }

    final wordEntry = await WordEntry.db.findById(session, wordEntryId);
    if (wordEntry == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Word entry not found.',
        retryable: false,
      );
    }

    if (pageNumber != null && pageNumber < 0) {
      throw WordLookupException(
        code: 'invalid_input',
        message: 'Page number cannot be negative.',
        retryable: false,
      );
    }

    final existing = await BookWord.db.findFirstRow(
      session,
      where: (t) => t.bookId.equals(bookId) & t.wordEntryId.equals(wordEntryId),
    );
    if (existing != null) {
      return existing;
    }

    final trimmedSnippet = contextSnippet?.trim();
    final cleanSnippet = (trimmedSnippet == null || trimmedSnippet.isEmpty)
        ? null
        : trimmedSnippet;

    final row = BookWord(
      bookId: bookId,
      wordEntryId: wordEntryId,
      pageNumber: pageNumber,
      contextSnippet: cleanSnippet,
      createdAt: DateTime.now().toUtc(),
    );

    try {
      return await BookWord.db.insertRow(session, row);
    } catch (_) {
      final concurrent = await BookWord.db.findFirstRow(
        session,
        where: (t) =>
            t.bookId.equals(bookId) & t.wordEntryId.equals(wordEntryId),
      );
      if (concurrent != null) {
        return concurrent;
      }
      rethrow;
    }
  }

  /// Lists all attached words for [bookId] after verifying book ownership.
  Future<List<BookWord>> getBookWords(Session session, int bookId) async {
    final authUserId = _requireAuthUserId(session);

    final book = await Book.db.findById(session, bookId);
    if (book == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Book not found.',
        retryable: false,
      );
    }
    if (book.authUserId != authUserId) {
      throw WordLookupException(
        code: 'forbidden',
        message: 'You do not have permission to view this book.',
        retryable: false,
      );
    }

    return BookWord.db.find(
      session,
      where: (t) => t.bookId.equals(bookId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
  }
}
