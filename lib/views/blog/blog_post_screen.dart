import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/blog_posts_data.dart';
import '../../widgets/glass_card.dart';
import 'blog_list_screen.dart';

class BlogPostScreen extends StatelessWidget {
  final String slug;
  const BlogPostScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    final post = findBlogPostBySlug(slug);

    if (post == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textSecondary,
            ),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/blog'),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "This guide doesn't exist, or it's been moved.",
                style: AppFonts.sans(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.go('/blog'),
                child: const Text('Back to Guides & Resources'),
              ),
            ],
          ),
        ),
      );
    }

    final related = relatedBlogPosts(post);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/blog'),
        ),
        title: Text(
          post.category,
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
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 18),
                Text(
                  post.title,
                  style: AppFonts.serif(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formatBlogDate(post.publishedDate),
                      style: AppFonts.sans(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${post.readTimeMinutes} min read',
                      style: AppFonts.sans(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                Container(height: 1, color: AppColors.border),
                const SizedBox(height: 36),
                _ArticleBody(content: post.content),
                const SizedBox(height: 48),
                _CtaCard(),
                if (related.isNotEmpty) ...[
                  const SizedBox(height: 56),
                  Container(height: 1, color: AppColors.border),
                  const SizedBox(height: 36),
                  Text(
                    'Related Guides',
                    style: AppFonts.serif(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...related.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _RelatedPostTile(post: r),
                    ),
                  ),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Splits article content on blank-line paragraph breaks. A paragraph
/// wrapped entirely in `**...**` is treated as a sub-heading rather than
/// body text — keeps long articles scannable without a separate markup
/// parser.
class _ArticleBody extends StatelessWidget {
  final String content;
  const _ArticleBody({required this.content});

  @override
  Widget build(BuildContext context) {
    final paragraphs = content.split('\n\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: paragraphs.map((raw) {
        final isHeading = raw.startsWith('**') && raw.endsWith('**');
        if (isHeading) {
          final text = raw.substring(2, raw.length - 2);
          return Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 12),
            child: Text(
              text,
              style: AppFonts.serif(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Text(
            raw,
            style: AppFonts.sans(
              fontSize: 16.5,
              height: 1.85,
              color: AppColors.textSecondary,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CtaCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(60)),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withAlpha(12), blurRadius: 24),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ready to put this into practice?',
            style: AppFonts.serif(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your applications for free.',
            style: AppFonts.sans(fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => context.push('/auth'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            child: Text(
              'Get Started Free',
              style: AppFonts.sans(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RelatedPostTile extends StatelessWidget {
  final BlogPost post;
  const _RelatedPostTile({required this.post});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => context.push('/blog/${post.slug}'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      style: AppFonts.sans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${post.readTimeMinutes} min read',
                      style: AppFonts.sans(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.primary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
