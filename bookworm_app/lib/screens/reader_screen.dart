import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/book.dart';
import '../theme/app_theme.dart';

class ReaderScreen extends StatefulWidget {
  final String bookTitle;
  final BookContent content;

  const ReaderScreen({
    super.key,
    required this.bookTitle,
    required this.content,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  // Reader settings
  double _fontSize = 17.0;
  double _lineHeight = 1.8;
  int _currentSection = 0;
  bool _showControls = true;

  // Reading progress
  double _scrollProgress = 0.0;

  late AnimationController _controlsAnimController;
  late Animation<double> _controlsFade;

  // Theme presets
  static const _themes = [
    {
      'name': 'Warm',
      'bg': Color(0xFFFAF3E0),
      'text': Color(0xFF3E2723),
      'accent': Color(0xFFBF360C),
    },
    {
      'name': 'Sepia',
      'bg': Color(0xFFF5E6CC),
      'text': Color(0xFF4E342E),
      'accent': Color(0xFF795548),
    },
    {
      'name': 'Night',
      'bg': Color(0xFF1A1A2E),
      'text': Color(0xFFE0E0E0),
      'accent': Color(0xFFE94560),
    },
    {
      'name': 'Dark',
      'bg': Color(0xFF121212),
      'text': Color(0xFFBDBDBD),
      'accent': Color(0xFF64B5F6),
    },
  ];
  int _selectedTheme = 0;

  @override
  void initState() {
    super.initState();
    _controlsAnimController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _controlsFade = CurvedAnimation(
      parent: _controlsAnimController,
      curve: Curves.easeInOut,
    );
    _controlsAnimController.forward();

    _scrollController.addListener(_onScroll);

  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controlsAnimController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.maxScrollExtent > 0) {
      setState(() {
        _scrollProgress = _scrollController.offset /
            _scrollController.position.maxScrollExtent;
      });
    }
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
      if (_showControls) {
        _controlsAnimController.forward();
      } else {
        _controlsAnimController.reverse();
      }
    });
  }

  Color get _bgColor => _themes[_selectedTheme]['bg'] as Color;
  Color get _textColor => _themes[_selectedTheme]['text'] as Color;
  Color get _accentColor => _themes[_selectedTheme]['accent'] as Color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          children: [
            // Main content
            _buildReaderContent(),
            // Top controls bar
            if (_showControls) _buildTopBar(),
            // Bottom controls bar
            if (_showControls) _buildBottomBar(),
            // Reading progress indicator
            _buildProgressBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildReaderContent() {
    final chapters = widget.content.chapters;
    if (chapters.isEmpty) {
      return Center(
        child: Text(
          'No content available',
          style: TextStyle(color: _textColor),
        ),
      );
    }

    final currentChapter = chapters[_currentSection];

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        24,
        _showControls ? 100 : 60,
        24,
        _showControls ? 140 : 60,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Text(
            currentChapter.title,
            style: GoogleFonts.playfairDisplay(
              fontSize: _fontSize + 8,
              fontWeight: FontWeight.w700,
              color: _textColor,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          // Progress info
          Text(
            'Section ${_currentSection + 1} of ${chapters.length}',
            style: TextStyle(
              color: _textColor.withValues(alpha: 0.5),
              fontSize: 13,
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 20),
            height: 1,
            color: _textColor.withValues(alpha: 0.1),
          ),
          // Content text
          SelectableText(
            currentChapter.content,
            style: GoogleFonts.merriweather(
              fontSize: _fontSize,
              color: _textColor,
              height: _lineHeight,
              letterSpacing: 0.2,
              wordSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 40),
          // Navigation buttons
          _buildNavigationButtons(),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    final chapters = widget.content.chapters;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (_currentSection > 0)
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _currentSection--;
                  _scrollController.jumpTo(0);
                });
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(
                    color: _accentColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_back_rounded,
                        color: _accentColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Previous',
                      style: TextStyle(
                        color: _accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_currentSection > 0 && _currentSection < chapters.length - 1)
          const SizedBox(width: 12),
        if (_currentSection < chapters.length - 1)
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _currentSection++;
                  _scrollController.jumpTo(0);
                });
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_accentColor, _accentColor.withValues(alpha: 0.8)],
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  boxShadow: [
                    BoxShadow(
                      color: _accentColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Next Section',
                      style: TextStyle(
                        color: _selectedTheme >= 2
                            ? Colors.white
                            : Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 20),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: _controlsFade,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            8,
            MediaQuery.of(context).padding.top + 8,
            16,
            12,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _bgColor,
                _bgColor.withValues(alpha: 0.95),
                _bgColor.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_rounded, color: _textColor),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.bookTitle,
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${(_scrollProgress * 100).toInt()}% read',
                      style: TextStyle(
                        color: _textColor.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Settings button
              IconButton(
                icon: Icon(Icons.settings_rounded, color: _textColor, size: 22),
                onPressed: _showSettingsSheet,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final chapters = widget.content.chapters;
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: _controlsFade,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).padding.bottom + 16,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                _bgColor,
                _bgColor.withValues(alpha: 0.95),
                _bgColor.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Section selector
              GestureDetector(
                onTap: _showSectionPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _accentColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.list_rounded, color: _accentColor, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        '${_currentSection + 1} / ${chapters.length}',
                        style: TextStyle(
                          color: _accentColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Font size controls
              Row(
                children: [
                  _buildControlButton(
                    Icons.text_decrease_rounded,
                    () {
                      if (_fontSize > 12) {
                        setState(() => _fontSize -= 1);
                      }
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${_fontSize.toInt()}',
                      style: TextStyle(
                        color: _textColor.withValues(alpha: 0.6),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _buildControlButton(
                    Icons.text_increase_rounded,
                    () {
                      if (_fontSize < 28) {
                        setState(() => _fontSize += 1);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _textColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: _textColor.withValues(alpha: 0.6), size: 20),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: LinearProgressIndicator(
        value: _scrollProgress,
        backgroundColor: Colors.transparent,
        valueColor: AlwaysStoppedAnimation<Color>(_accentColor),
        minHeight: 3,
      ),
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _selectedTheme >= 2
          ? AppTheme.cardDark
          : const Color(0xFFF5F5F5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusXLarge),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isNightTheme = _selectedTheme >= 2;
            final sheetTextColor =
                isNightTheme ? AppTheme.textPrimary : Colors.black87;
            final sheetMutedColor =
                isNightTheme ? AppTheme.textMuted : Colors.black45;

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: sheetMutedColor.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Reading Settings',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: sheetTextColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Theme selector
                  Text(
                    'Theme',
                    style: TextStyle(
                      color: sheetMutedColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(_themes.length, (index) {
                      final theme = _themes[index];
                      final isSelected = _selectedTheme == index;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setSheetState(() {});
                            setState(() {
                              _selectedTheme = index;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: theme['bg'] as Color,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusSmall),
                              border: Border.all(
                                color: isSelected
                                    ? theme['accent'] as Color
                                    : Colors.grey.withValues(alpha: 0.3),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                theme['name'] as String,
                                style: TextStyle(
                                  color: theme['text'] as Color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  // Line height
                  Text(
                    'Line Spacing',
                    style: TextStyle(
                      color: sheetMutedColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Slider(
                    value: _lineHeight,
                    min: 1.2,
                    max: 2.5,
                    divisions: 13,
                    activeColor: _accentColor,
                    inactiveColor: sheetMutedColor.withValues(alpha: 0.2),
                    label: _lineHeight.toStringAsFixed(1),
                    onChanged: (value) {
                      setSheetState(() {});
                      setState(() => _lineHeight = value);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSectionPicker() {
    final chapters = widget.content.chapters;
    showModalBottomSheet(
      context: context,
      backgroundColor: _selectedTheme >= 2
          ? AppTheme.cardDark
          : const Color(0xFFF5F5F5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusXLarge),
        ),
      ),
      isScrollControlled: true,
      builder: (context) {
        final isNightTheme = _selectedTheme >= 2;
        final sheetTextColor =
            isNightTheme ? AppTheme.textPrimary : Colors.black87;
        final sheetMutedColor =
            isNightTheme ? AppTheme.textMuted : Colors.black45;

        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          maxChildSize: 0.8,
          minChildSize: 0.3,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: sheetMutedColor.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Sections',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: sheetTextColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: chapters.length,
                      itemBuilder: (context, index) {
                        final isActive = index == _currentSection;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _currentSection = index;
                              _scrollController.jumpTo(0);
                            });
                            Navigator.pop(context);
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? _accentColor.withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusSmall,
                              ),
                              border: isActive
                                  ? Border.all(
                                      color:
                                          _accentColor.withValues(alpha: 0.3),
                                    )
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? _accentColor
                                        : sheetMutedColor
                                            .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: isActive
                                            ? Colors.white
                                            : sheetMutedColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    chapters[index].title,
                                    style: TextStyle(
                                      color: isActive
                                          ? _accentColor
                                          : sheetTextColor,
                                      fontSize: 14,
                                      fontWeight: isActive
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                                if (isActive)
                                  Icon(
                                    Icons.play_arrow_rounded,
                                    color: _accentColor,
                                    size: 20,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
