import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/blog_posts_data.dart';
import '../../widgets/glass_card.dart';

Color categoryColor(String category) {
  switch (category) {
    case 'Scholarships':
      return AppColors.emerald;
    case 'Competitions':
      return AppColors.teal;
    case 'Curriculum':
      return AppColors.amber;
    case 'University Guidance':
    default:
      return AppColors.violet;
  }
}

Color categoryGlow(String category) {
  switch (category) {
    case 'Scholarships':
      return AppColors.emeraldGlow;
    case 'Competitions':
      return AppColors.tealGlow;
    case 'Curriculum':
      return AppColors.amberGlow;
    case 'University Guidance':
    default:
      return AppColors.violetGlow;
  }
}

String formatBlogDate(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

class BlogListScreen extends StatefulWidget {
  const BlogListScreen({super.key});

  @override
  State<BlogListScreen> createState() => _BlogListScreenState();
}

class _BlogListScreenState extends State<BlogListScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final posts = _selectedCategory == 'All'
        ? kBlogPosts
        : kBlogPosts.where((p) => p.category == _selectedCategory).toList();
    final sorted = [...posts]
      ..sort((a, b) => b.publishedDate.compareTo(a.publishedDate));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text(
          'Guides & Resources',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1060),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Guides & Resources',
                  style: AppFonts.serif(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Practical advice for ambitious students and parents '
                  'navigating university applications.',
                  style: AppFonts.sans(fontSize: 14, height: 1.6),
                ),
                const SizedBox(height: 28),
                _CategoryFilterRow(
                  selected: _selectedCategory,
                  onSelected: (c) => setState(() => _selectedCategory = c),
                ),
                const SizedBox(height: 28),
                if (sorted.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'No guides in this category yet. Check back soon.',
                      style: AppFonts.sans(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 720;
                      if (!isWide) {
                        return Column(
                          children: sorted
                              .map(
                                (p) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _BlogPostCard(post: p),
                                ),
                              )
                              .toList(),
                        );
                      }
                      return Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        children: sorted
                            .map(
                              (p) => SizedBox(
                                width: (constraints.maxWidth - 40) / 3,
                                child: _BlogPostCard(post: p),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryFilterRow extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const _CategoryFilterRow({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final categories = ['All', ...kBlogCategories];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: categories.map((c) {
        final isSelected = c == selected;
        return ClickableCursor(
          child: GestureDetector(
            onTap: () => onSelected(c),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryGlow
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                c,
                style: AppFonts.sans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.primaryLight
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _BlogPostCard extends StatelessWidget {
  final BlogPost post;
  const _BlogPostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.push('/blog/${post.slug}'),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: categoryGlow(post.category),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  post.category,
                  style: AppFonts.sans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: categoryColor(post.category),
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                post.title,
                style: AppFonts.serif(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                post.excerpt,
                style: AppFonts.sans(fontSize: 13, height: 1.6),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${post.readTimeMinutes} min read',
                    style: AppFonts.sans(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatBlogDate(post.publishedDate),
                    style: AppFonts.sans(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
