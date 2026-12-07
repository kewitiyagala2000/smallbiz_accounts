
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/user_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/colors.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/notification_bell.dart';

import 'add_category_screen.dart';
import 'edit_category_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 2,
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCategories();
    });
  }

  Future<void> _loadCategories() async {
    final userProvider =
    Provider.of<UserProvider>(context, listen: false);

    final categoryProvider =
    Provider.of<CategoryProvider>(context, listen: false);

    final user = userProvider.user;

    if (user == null) return;

    await categoryProvider.loadCategories(user.id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CategoryProvider>(context);
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      body: Column(
        children: [
          // Header Section
          GradientBackground(
            hasBottomRadius: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizations.categories,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          localizations.manageCategories,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Notification Bell
                  const NotificationBell(
                    iconColor: Colors.white,
                  ),
                ],
              ),
            ),
          ),

          // Expense and Income Tabs
          TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(
                text: localizations.expense.toUpperCase(),
              ),
              Tab(
                text: localizations.income.toUpperCase(),
              ),
            ],
          ),

          // Category Lists
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCategoryList(
                  categories: provider.expenseCategories,
                  localizations: localizations,
                ),
                _buildCategoryList(
                  categories: provider.incomeCategories,
                  localizations: localizations,
                ),
              ],
            ),
          ),
        ],
      ),

      // Add Category Button
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddCategoryScreen(
                type: _tabController.index == 0
                    ? CategoryType.expense
                    : CategoryType.income,
              ),
            ),
          );

          if (!mounted) return;

          await _loadCategories();
        },
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Category List
  Widget _buildCategoryList({
    required List<CategoryModel> categories,
    required AppLocalizations localizations,
  }) {
    if (categories.isEmpty) {
      return Center(
        child: Text(localizations.noCategories),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Text(
              category.icon,
              style: const TextStyle(fontSize: 24),
            ),

            title: Text(category.name),

            subtitle: Text(
              category.isDefault
                  ? localizations.defaultCategory
                  : localizations.customCategory,
            ),

            // Open Edit Category Screen
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditCategoryScreen(
                    category: category,
                  ),
                ),
              );

              if (!mounted) return;

              await _loadCategories();
            },

            // Delete Custom Category
            trailing: category.isDefault
                ? null
                : IconButton(
              icon: const Icon(
                Icons.delete,
                color: Colors.red,
              ),
              onPressed: () {
                _deleteCategory(category);
              },
            ),
          ),
        );
      },
    );
  }

  // Delete Category Function
  Future<void> _deleteCategory(
      CategoryModel category,
      ) async {
    final userProvider =
    Provider.of<UserProvider>(context, listen: false);

    final provider =
    Provider.of<CategoryProvider>(context, listen: false);

    final user = userProvider.user;

    if (user == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Category'),
          content: Text(
            'Are you sure you want to delete ${category.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    await provider.deleteCategory(
      category.id,
      user.id,
    );

    if (!mounted) return;

    await _loadCategories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
