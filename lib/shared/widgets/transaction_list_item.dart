import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/transaction.dart';
import '../formatters/currency_formatter.dart';
import 'category_icon.dart';

class TransactionListItem extends StatelessWidget {
  const TransactionListItem({
    required this.transaction,
    required this.secondaryText,
    this.compactCategoryRow = false,
    super.key,
  });

  final Transaction transaction;
  final String secondaryText;
  final bool compactCategoryRow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final colorScheme = theme.colorScheme;
    final amountColor = transaction.amountMinorUnits == 0
        ? colorScheme.onSurfaceVariant
        : transaction.type == TransactionType.income
        ? colorScheme.primary
        : colorScheme.error;
    final amount = CurrencyFormatter.formatMinorUnits(
      transaction.amountMinorUnits,
      Localizations.localeOf(context),
    );
    final typeLabel = transaction.amountMinorUnits == 0
        ? l.neutral
        : transaction.type == TransactionType.income
        ? l.income
        : l.expense;
    final semanticLabel = compactCategoryRow
        ? '$secondaryText. $typeLabel. $amount.'
        : '${transaction.description}. $typeLabel. $amount.';

    return Semantics(
      label: semanticLabel,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: compactCategoryRow
              ? _buildCompactRow(
                  amount: amount,
                  amountColor: amountColor,
                  theme: theme,
                )
              : _buildDefaultRow(
                  amount: amount,
                  amountColor: amountColor,
                  theme: theme,
                  typeLabel: typeLabel,
                ),
        ),
      ),
    );
  }

  Widget _buildCompactRow({
    required String amount,
    required Color amountColor,
    required ThemeData theme,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final amountMaxWidth = constraints.maxWidth * 0.45;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CategoryIcon(
              icon: transaction.category.icon,
              iconAssetPath: transaction.category.iconAssetPath,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                secondaryText,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: amountMaxWidth),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  amount,
                  maxLines: 1,
                  softWrap: false,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: amountColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDefaultRow({
    required String amount,
    required Color amountColor,
    required ThemeData theme,
    required String typeLabel,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CategoryIcon(
          icon: transaction.category.icon,
          iconAssetPath: transaction.category.iconAssetPath,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaction.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                secondaryText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                typeLabel,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                amount,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
