import 'package:flutter/material.dart';

import '../../../l10n/category_localizations.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../models/transaction.dart';
import '../../../shared/widgets/transaction_list_item.dart';

class LedgerTransactionRow extends StatelessWidget {
  const LedgerTransactionRow({required this.transaction, super.key});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return TransactionListItem(
      transaction: transaction,
      secondaryText: localizedCategoryLabel(l, transaction.category),
      compactCategoryRow: true,
    );
  }
}
