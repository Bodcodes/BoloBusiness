
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/customer.dart';
import '../models/udhaar_transaction.dart';
import '../providers/business_provider.dart';

class CustomerDetailsScreen extends StatelessWidget {
  final String customerId;

  const CustomerDetailsScreen({
    super.key,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final business = context.watch<BusinessProvider>();
    final customer = business.getCustomerById(customerId);

    final currency = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );

    if (customer == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('Customer not found'),
        ),
      );
    }

    final balance =
        business.getCustomerBalance(customerId);

    final totalCredit =
        business.getCustomerTotalCredit(customerId);

    final totalRepaid =
        business.getCustomerTotalRepayments(customerId);

    final history =
        business.getCustomerTransactions(customerId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => CustomerFormDialog(
                  customer: customer,
                ),
              );
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.lightGreen,
              child: Text(
                customer.name.characters.first.toUpperCase(),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            customer.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          if (customer.phone.isNotEmpty)
            Text(
              customer.phone,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textLight,
              ),
            ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Outstanding Balance',
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 12),

                Text(
                  currency.format(balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  balance > 0
                      ? 'Payment pending'
                      : 'Fully settled',
                  style: TextStyle(
                    color: balance > 0
                        ? Colors.orangeAccent
                        : Colors.greenAccent,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: buildAmountCard(
                  'Total Credit',
                  currency.format(totalCredit),
                  AppColors.red,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: buildAmountCard(
                  'Total Repaid',
                  currency.format(totalRepaid),
                  AppColors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.red,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => UdhaarEntryDialog(
                        customerId: customerId,
                        type: UdhaarTransactionType.credit,
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Credit'),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                  ),
                  onPressed: balance <= 0
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            builder: (_) => UdhaarEntryDialog(
                              customerId: customerId,
                              type: UdhaarTransactionType.repayment,
                            ),
                          );
                        },
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Repayment'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          const Text(
            'Transaction History',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 12),

          if (history.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('No Udhaar transactions yet'),
              ),
            )
          else
            ...history.map((transaction) {
              final isCredit = transaction.type ==
                  UdhaarTransactionType.credit;

              final color = isCredit
                  ? AppColors.red
                  : AppColors.green;

              return Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withAlpha(25),
                    child: Icon(
                      isCredit
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: color,
                    ),
                  ),

                  title: Text(
                    transaction.description,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(
                    '${isCredit ? "Credit" : "Repayment"} • '
                    '${DateFormat("dd MMM, hh:mm a").format(transaction.date.toLocal())}',
                  ),

                  trailing: Text(
                    '${isCredit ? "+" : "-"}'
                    '${currency.format(transaction.amount)}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget buildAmountCard(
    String title,
    String amount,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textLight,
            ),
          ),

          const SizedBox(height: 8),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================
// ADD OR EDIT CUSTOMER
// =====================================

class CustomerFormDialog extends StatefulWidget {
  final Customer? customer;

  const CustomerFormDialog({
    super.key,
    this.customer,
  });

  @override
  State<CustomerFormDialog> createState() =>
      _CustomerFormDialogState();
}

class _CustomerFormDialogState
    extends State<CustomerFormDialog> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;

  bool saving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.customer?.name ?? '',
    );

    phoneController = TextEditingController(
      text: widget.customer?.phone ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> saveCustomer() async {
    if (saving || !formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      saving = true;
      errorMessage = null;
    });

    final business = context.read<BusinessProvider>();

    try {
      if (widget.customer == null) {
        await business.addCustomer(
          name: nameController.text,
          phone: phoneController.text,
        );
      } else {
        await business.updateCustomer(
          id: widget.customer!.id,
          name: nameController.text,
          phone: phoneController.text,
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          errorMessage = 'Could not save customer. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.customer == null
            ? 'Add Customer'
            : 'Edit Customer',
      ),

      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                enabled: !saving,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Enter customer name';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: phoneController,
                enabled: !saving,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number (Optional)',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(
                      color: AppColors.red,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: saving
              ? null
              : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        FilledButton(
          onPressed: saving ? null : saveCustomer,
          child: Text(saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}

// =====================================
// CREDIT AND REPAYMENT DIALOG
// =====================================

class UdhaarEntryDialog extends StatefulWidget {
  final String customerId;
  final UdhaarTransactionType type;

  const UdhaarEntryDialog({
    super.key,
    required this.customerId,
    required this.type,
  });

  @override
  State<UdhaarEntryDialog> createState() =>
      _UdhaarEntryDialogState();
}

class _UdhaarEntryDialogState
    extends State<UdhaarEntryDialog> {
  final formKey = GlobalKey<FormState>();

  final amountController = TextEditingController();
  final descriptionController = TextEditingController();

  bool saving = false;
  String? errorMessage;

  bool get isCredit =>
      widget.type == UdhaarTransactionType.credit;

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> saveEntry() async {
    if (saving || !formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      saving = true;
      errorMessage = null;
    });

    try {
      await context
          .read<BusinessProvider>()
          .addUdhaarTransaction(
            customerId: widget.customerId,
            amount: double.parse(amountController.text),
            description: descriptionController.text,
            type: widget.type,
          );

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
    final business = context.watch<BusinessProvider>();

    final balance = business.getCustomerBalance(
      widget.customerId,
    );

    final currency = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );

    return AlertDialog(
      title: Text(
        isCredit ? 'Add Credit' : 'Record Repayment',
      ),

      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isCredit) ...[
                Text(
                  'Outstanding: ${currency.format(balance)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.red,
                  ),
                ),

                const SizedBox(height: 16),
              ],

              TextFormField(
                controller: amountController,
                enabled: !saving,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),

                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  final amount = double.tryParse(
                    value ?? '',
                  );

                  if (amount == null ||
                      !amount.isFinite ||
                      amount <= 0 ||
                      amount > 1000000000) {
                    return 'Enter a valid amount';
                  }

                  if ((amount * 100 -
                              (amount * 100).round())
                          .abs() >
                      0.00001) {
                    return 'Use at most 2 decimal places';
                  }

                  if (!isCredit && amount > balance) {
                    return 'Amount exceeds outstanding balance';
                  }

                  return null;
                },
              ),

              if (!isCredit)
                TextButton(
                  onPressed: saving
                      ? null
                      : () {
                          amountController.text =
                              balance.toStringAsFixed(2);
                        },
                  child: const Text('Pay Full Balance'),
                ),

              const SizedBox(height: 16),

              TextFormField(
                controller: descriptionController,
                enabled: !saving,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: isCredit
                      ? 'Example: Grocery purchase'
                      : 'Example: Cash repayment',
                  border: const OutlineInputBorder(),
                ),
              ),

              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(
                      color: AppColors.red,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: saving
              ? null
              : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: isCredit
                ? AppColors.red
                : AppColors.green,
          ),
          onPressed: saving ? null : saveEntry,
          child: Text(
            saving
                ? 'Saving...'
                : isCredit
                    ? 'Add Credit'
                    : 'Record Payment',
          ),
        ),
      ],
    );
  }
}
