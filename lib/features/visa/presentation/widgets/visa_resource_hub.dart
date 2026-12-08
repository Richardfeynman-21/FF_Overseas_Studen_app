import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/stitch_action_chip.dart';
import '../../../../shared/widgets/stitch_card.dart';

class VisaResourceItem {
  final String id;
  final String title;
  final String category; // 'FAQ', 'Financial', 'Academic', 'Intent'
  final String readTime;
  final String summary;
  final List<String> bulletPoints;

  const VisaResourceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.readTime,
    required this.summary,
    required this.bulletPoints,
  });
}

class VisaResourceHub extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;

  static const List<VisaResourceItem> allResources = [
    VisaResourceItem(
      id: 'res-faq-1',
      title: 'DS-160 Confirmation Barcode & CEAC Common Errors',
      category: 'FAQ',
      readTime: '3 min read',
      summary:
          'Ensure your barcode prints crisply without smudging. Never bring an outdated barcode if you make DS-160 corrections after scheduling.',
      bulletPoints: [
        'CEAC session times out after 20 minutes; save your Application ID immediately.',
        'Surname and Given Name must strictly match Machine Readable Zone (MRZ) of passport.',
        'Ensure the photo uploaded passes the US State Dept 600x600 px biometric validation.',
      ],
    ),
    VisaResourceItem(
      id: 'res-fin-1',
      title: 'Liquid Funds vs Fixed Assets: Consular Proof Standards',
      category: 'Financial',
      readTime: '4 min read',
      summary:
          'Consular officers focus primarily on liquid funds for Year 1 tuition & living expenses, plus sustainable family income for subsequent years.',
      bulletPoints: [
        'Year 1 Total Cost of Attendance (COA) on I-20 must be covered 100% by readily liquid funds.',
        'Acceptable liquid proofs: Savings bank balances (6-month vintage), Fixed Deposits, and Sanctioned Education Loans.',
        'Provident Fund (PF) can be shown if accompanied by an official employer withdrawal rule certificate.',
        'Real estate valuation can demonstrate strong overall family net worth but cannot substitute Year 1 liquid tuition.',
      ],
    ),
    VisaResourceItem(
      id: 'res-acad-1',
      title: 'Academic Justification: "Why This University & Major?"',
      category: 'Academic',
      readTime: '3 min read',
      summary:
          'Avoid generic answers like "It is high ranked and beautiful campus." Articulate 2 specific professors, research labs, or curriculum specializations.',
      bulletPoints: [
        'Mention specific courses (e.g. Distributed Systems, Deep Reinforcement Learning) not offered in your home institution.',
        'Highlight why now: connect your undergraduate coursework and capstone project directly to the graduate focus.',
        'Keep answer concise: 30 to 45 seconds maximum with confident delivery.',
      ],
    ),
    VisaResourceItem(
      id: 'res-intent-1',
      title: 'Proving Non-Immigrant Intent & Strong Ties to India',
      category: 'Intent',
      readTime: '5 min read',
      summary:
          'Under Section 214(b) of INA, all applicants are presumed to intend immigration unless they prove convincing ties to their home country.',
      bulletPoints: [
        'Identify specific high-growth sectors in India (e.g., FinTech, Renewable Energy, AI Infra) where your degree confers immediate value.',
        'Quote realistic salary multiples and target Indian companies (e.g., TCS Research, Microsoft India, Flipkart) you plan to join.',
        'Mention family roots, responsibilities, or property that naturally ground your long-term return.',
      ],
    ),
    VisaResourceItem(
      id: 'res-faq-2',
      title: 'MRV Visa Fee Receipt Validity & Rescheduling Rules',
      category: 'FAQ',
      readTime: '2 min read',
      summary:
          'US Visa Scheduling fee receipts remain valid for 365 days from payment date. You are allowed up to 4 appointment reschedules without forfeiting the fee.',
      bulletPoints: [
        'Always schedule both VAC (Biometrics) and Consular Interview in sequence.',
        'VAC biometrics must be completed at least 24 hours prior to consular interview.',
      ],
    ),
  ];

  const VisaResourceHub({
    super.key,
    required this.selectedCategory,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const categories = ['All', 'FAQ', 'Financial', 'Academic', 'Intent'];

    final filtered = selectedCategory == 'All'
        ? allResources
        : allResources.where((r) => r.category == selectedCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Interview Prep Resource Hub',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  'Curated guides on officer psychology, finances, & 214(b)',
                  style: AppTextStyles.caption.copyWith(
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMutedLight,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((cat) {
              final isSelected = selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: StitchActionChip(
                  label: cat,
                  isSelected: isSelected,
                  onSelected: () => onSelectCategory(cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        // Resources List
        ...filtered.map((item) => _buildResourceCard(context, item)),
      ],
    );
  }

  Widget _buildResourceCard(BuildContext context, VisaResourceItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: StitchCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(item.category)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.category.toUpperCase(),
                    style: TextStyle(
                      color: _getCategoryColor(item.category),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMutedLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.readTime,
                      style: AppTextStyles.caption.copyWith(
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textMutedLight,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: AppTextStyles.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.summary,
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            // Bullet points
            ...item.bulletPoints.map((bp) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          bp,
                          style: AppTextStyles.caption.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'FAQ':
        return AppColors.primary;
      case 'Financial':
        return AppColors.statusSuccess;
      case 'Academic':
        return AppColors.secondary;
      case 'Intent':
        return AppColors.accentRed;
      default:
        return AppColors.primary;
    }
  }
}
