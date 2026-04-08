import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import '../theme/app_theme.dart';
import '../widgets/book_card.dart';
import 'search_screen.dart';
import 'book_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final BookService _bookService = BookService();
  final ScrollController _scrollController = ScrollController();

  List<Book> _trendingBooks = [];
  final Map<String, List<Book>> _categoryBooks = {};
  bool _isLoading = true;
  String _selectedCategory = 'fiction';

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> _categories = [
    {'label': 'Fiction', 'key': 'fiction', 'icon': Icons.auto_stories_rounded},
    {'label': 'Science', 'key': 'science', 'icon': Icons.science_rounded},
    {'label': 'History', 'key': 'history', 'icon': Icons.history_edu_rounded},
    {'label': 'Fantasy', 'key': 'fantasy', 'icon': Icons.castle_rounded},
    {'label': 'Romance', 'key': 'romance', 'icon': Icons.favorite_rounded},
    {'label': 'Mystery', 'key': 'mystery', 'icon': Icons.search_rounded},
    {
      'label': 'Philosophy',
      'key': 'philosophy',
      'icon': Icons.psychology_rounded
    },
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _loadData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final trending = await _bookService.getTrendingBooks();
      final categoryBooks =
          await _bookService.getBooksBySubject(_selectedCategory);

      if (mounted) {
        setState(() {
          _trendingBooks = trending;
          _categoryBooks[_selectedCategory] = categoryBooks;
          _isLoading = false;
        });
        _fadeController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _fadeController.forward();
      }
    }
  }

  Future<void> _loadCategory(String category) async {
    if (_categoryBooks.containsKey(category)) {
      setState(() => _selectedCategory = category);
      return;
    }

    setState(() => _selectedCategory = category);
    try {
      final books = await _bookService.getBooksBySubject(category);
      if (mounted) {
        setState(() {
          _categoryBooks[category] = books;
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  void _navigateToDetail(Book book) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) =>
            BookDetailScreen(book: book),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // App Bar
              SliverToBoxAdapter(child: _buildAppBar()),
              // Search Bar
              SliverToBoxAdapter(child: _buildSearchBar()),
              // Trending Section
              SliverToBoxAdapter(child: _buildTrendingSection()),
              // Categories
              SliverToBoxAdapter(child: _buildCategorySelector()),
              // Category Books
              SliverToBoxAdapter(child: _buildCategoryBooks()),
              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BookWorm',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Discover your next read',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: AppTheme.accent,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SearchScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          border: Border.all(color: AppTheme.dividerColor.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: AppTheme.textMuted),
            const SizedBox(width: 12),
            Text(
              'Search for books, authors...',
              style: TextStyle(
                color: AppTheme.textMuted,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: AppTheme.accent,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingSection() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: '🔥 Trending Now',
            subtitle: 'Most popular books today',
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 280,
            child: _isLoading
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 20),
                    itemCount: 5,
                    itemBuilder: (context, index) =>
                        const ShimmerBookCard(),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(left: 20),
                    itemCount: _trendingBooks.length,
                    itemBuilder: (context, index) {
                      return BookCard(
                        book: _trendingBooks[index],
                        onTap: () =>
                            _navigateToDetail(_trendingBooks[index]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const SectionHeader(
          title: '📚 Browse Categories',
          subtitle: 'Explore by genre',
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(left: 20),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final cat = _categories[index];
              return CategoryChip(
                label: cat['label'],
                icon: cat['icon'],
                isSelected: _selectedCategory == cat['key'],
                onTap: () => _loadCategory(cat['key']),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCategoryBooks() {
    final books = _categoryBooks[_selectedCategory];

    if (books == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.accent),
        ),
      );
    }

    if (books.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: Text(
            'No books found in this category',
            style: TextStyle(color: AppTheme.textMuted),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: books.take(10).map((book) {
          return BookListTile(
            book: book,
            onTap: () => _navigateToDetail(book),
          );
        }).toList(),
      ),
    );
  }
}
