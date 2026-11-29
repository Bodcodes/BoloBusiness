import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/transaction.dart';
import '../providers/business_provider.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final searchController = TextEditingController();

  String searchQuery = '';
  String selectedFilter = 'All';

  final currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final business = context.watch<BusinessProvider>();

    final transactions = business.transactions.where((transaction) {
      final matchesSearch = transaction.title.toLowerCase().contains(
        searchQuery.trim().toLowerCase(),
      );

      final matchesFilter =
          selectedFilter == 'All' ||
          (selectedFilter == 'Sales' &&
              transaction.type == TransactionType.sale) ||
          (selectedFilter == 'Expenses' &&
              transaction.type == TransactionType.expense);

      return matchesSearch && matchesFilter;
    }).toList();

    if (business.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),

        children: [
          const Text(
            'Business Ledger',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Track your sales and business expenses.',
            style: TextStyle(color: AppColors.textLight),
          ),

          const SizedBox(height: 24),

          // DAILY CASH SURPLUS
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(24),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Cash Surplus",
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),

                const SizedBox(height: 12),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,

                  child: Text(
                    currency.format(business.cashSurplus),
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: business.cashSurplus >= 0
                          ? const Color(0xFF86EFAC)
                          : const Color(0xFFFCA5A5),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${business.todayTransactions.length} transactions today',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // SALES AND EXPENSE STATISTICS
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 140,

            children: [
              buildStatCard(
                "Today's Sales",
                currency.format(business.totalSales),
                Icons.arrow_downward,
                AppColors.green,
              ),

              buildStatCard(
                "Today's Expenses",
                currency.format(business.totalExpenses),
                Icons.arrow_upward,
                AppColors.red,
              ),

              buildStatCard(
                'All-time Sales',
                currency.format(business.allTimeSales),
                Icons.trending_up,
                AppColors.green,
              ),

              buildStatCard(
                'All-time Expenses',
                currency.format(business.allTimeExpenses),
                Icons.receipt_long_outlined,
                AppColors.red,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // SEARCH
          TextField(
            controller: searchController,

            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },

            decoration: InputDecoration(
              hintText: 'Search transactions...',
              prefixIcon: const Icon(Icons.search),

              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),

                      onPressed: () {
                        searchController.clear();

                        setState(() {
                          searchQuery = '';
                        });
                      },
                    )
                  : null,

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // TRANSACTION FILTERS
          Wrap(
            spacing: 8,
            runSpacing: 8,

            children: ['All', 'Sales', 'Expenses'].map((filter) {
              return ChoiceChip(
                label: Text(filter),

                selected: selectedFilter == filter,

                selectedColor: AppColors.lightGreen,

                onSelected: (_) {
                  setState(() {
                    selectedFilter = filter;
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Transactions (${transactions.length})',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),

              if (searchQuery.isNotEmpty || selectedFilter != 'All')
                TextButton(
                  onPressed: () {
                    searchController.clear();

                    setState(() {
                      searchQuery = '';
                      selectedFilter = 'All';
                    });
                  },

                  child: const Text('Reset'),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // EMPTY STATE
          if (transactions.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 60,
                    color: AppColors.textLight,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    business.transactions.isEmpty
                        ? 'No transactions yet'
                        : 'No matching transactions',

                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    business.transactions.isEmpty
                        ? 'Add your first sale or expense to get started.'
                        : 'Try changing your search or filters.',

                    textAlign: TextAlign.center,

                    style: const TextStyle(color: AppColors.textLight),
                  ),
                ],
              ),
            )
          else
            ...transactions.map(buildTransactionCard),
        ],
      ),

      // UNIQUE HERO TAG
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'ledger_fab',

        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,

        onPressed: () {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const AddTransactionDialog(),
          );
        },

        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
      ),
    );
  }

  // =====================================
  // STATISTICS CARD
  // =====================================

  Widget buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(icon, color: color),

          const SizedBox(height: 8),

          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(fontSize: 13, color: AppColors.textLight),
          ),

          const SizedBox(height: 6),

          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,

              child: Text(
                value,

                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // TRANSACTION CARD
  // =====================================

  Widget buildTransactionCard(BusinessTransaction transaction) {
    final isSale = transaction.type == TransactionType.sale;

    final color = isSale ? AppColors.green : AppColors.red;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,

          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: color.withAlpha(25),

              child: Icon(
                isSale ? Icons.arrow_downward : Icons.arrow_upward,
                color: color,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,

                children: [
                  Text(
                    transaction.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.navy,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    isSale ? 'Sale' : 'Expense',

                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    DateFormat('dd MMM yyyy, hh:mm a')
                        .format(transaction.date.toLocal()),

                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,

                child: Text(
                  '${isSale ? "+" : "-"}'
                  '${currency.format(transaction.amount)}',

                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
            ),

            PopupMenuButton<String>(
              tooltip: 'Transaction options',

              onSelected: (value) {
                if (value == 'edit') {
                  showDialog(
                    context: context,
                    barrierDismissible: false,

                    builder: (_) =>
                        AddTransactionDialog(transaction: transaction),
                  );
                } else if (value == 'delete') {
                  confirmDelete(transaction);
                }
              },

              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',

                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 10),
                      Text('Edit'),
                    ],
                  ),
                ),

                PopupMenuItem(
                  value: 'delete',

                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: AppColors.red),

                      SizedBox(width: 10),

                      Text('Delete', style: TextStyle(color: AppColors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // DELETE CONFIRMATION
  // =====================================

  Future<void> confirmDelete(BusinessTransaction transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Transaction?'),

        content: Text(
          'Are you sure you want to delete '
          '"${transaction.title}"?\n\n'
          'This action cannot be undone.',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },

            child: const Text('Cancel'),
          ),

          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),

            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await context.read<BusinessProvider>().deleteTransaction(transaction.id);

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Transaction deleted')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete transaction.')),
        );
      }
    }
  }
}

// =====================================
// ADD AND EDIT TRANSACTION DIALOG
// =====================================

class AddTransactionDialog extends StatefulWidget {
  final BusinessTransaction? transaction;

  const AddTransactionDialog({super.key, this.transaction});

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController titleController;
  late final TextEditingController amountController;

  late TransactionType selectedType;

  bool saving = false;

  String? errorMessage;

  bool get editing => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    final transaction = widget.transaction;

    titleController = TextEditingController(text: transaction?.title ?? '');

    amountController = TextEditingController(
      text: transaction?.amount.toStringAsFixed(2) ?? '',
    );

    selectedType = transaction?.type ?? TransactionType.sale;
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> saveTransaction() async {
    if (saving || !formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      saving = true;
      errorMessage = null;
    });

    final business = context.read<BusinessProvider>();

    final amount = double.parse(amountController.text.trim());

    final normalizedAmount = (amount * 100).round() / 100;

    try {
      if (editing) {
        await business.updateTransaction(
          id: widget.transaction!.id,
          title: titleController.text.trim(),
          amount: normalizedAmount,
          type: selectedType,
        );
      } else {
        await business.addTransaction(
          title: titleController.text.trim(),
          amount: normalizedAmount,
          type: selectedType,
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          saving = false;

          errorMessage = error is ArgumentError
              ? error.message.toString()
              : 'Could not save transaction. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !saving,

      child: AlertDialog(
        title: Text(editing ? 'Edit Transaction' : 'Add Transaction'),

        content: SizedBox(
          width: 400,

          child: SingleChildScrollView(
            child: Form(
              key: formKey,

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  // TRANSACTION TYPE

                  SegmentedButton<TransactionType>(
                    segments: const [
                      ButtonSegment(
                        value: TransactionType.sale,
                        label: Text('Sale'),
                        icon: Icon(Icons.arrow_downward),
                      ),

                      ButtonSegment(
                        value: TransactionType.expense,
                        label: Text('Expense'),
                        icon: Icon(Icons.arrow_upward),
                      ),
                    ],

                    selected: {selectedType},

                    onSelectionChanged: saving
                        ? null
                        : (selection) {
                            setState(() {
                              selectedType = selection.first;
                            });
                          },
                  ),

                  const SizedBox(height: 24),

                  // DESCRIPTION
                  TextFormField(
                    controller: titleController,
                    enabled: !saving,

                    decoration: InputDecoration(
                      labelText: 'Description',

                      hintText: selectedType == TransactionType.sale
                          ? 'Example: Grocery sale'
                          : 'Example: Electricity bill',

                      border: const OutlineInputBorder(),
                    ),

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a description';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // AMOUNT
                  TextFormField(
                    controller: amountController,
                    enabled: !saving,

                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),

                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                      border: OutlineInputBorder(),
                    ),

                    validator: (value) {
                      final amount = double.tryParse(value?.trim() ?? '');

                      if (amount == null ||
                          !amount.isFinite ||
                          amount <= 0 ||
                          amount > 1000000000) {
                        return 'Enter a valid positive amount';
                      }

                      final paise = (amount * 100).round();

                      if (paise <= 0 || (amount * 100 - paise).abs() > 0.0001) {
                        return 'Maximum 2 decimal places';
                      }

                      return null;
                    },
                  ),

                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),

                      child: Text(
                        errorMessage!,

                        style: const TextStyle(color: AppColors.red),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),

        actions: [
          TextButton(
            onPressed: saving
                ? null
                : () {
                    Navigator.pop(context);
                  },

            child: const Text('Cancel'),
          ),

          FilledButton(
            onPressed: saving ? null : saveTransaction,

            child: Text(
              saving
                  ? 'Saving...'
                  : editing
                  ? 'Save Changes'
                  : 'Add Transaction',
            ),
          ),
        ],
      ),
    );
  }
}
