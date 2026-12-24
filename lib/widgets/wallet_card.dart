import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:isar/isar.dart';

import '../core/enums/app_enums.dart';
import '../core/theme.dart';
import '../core/utils/number_utils.dart';
import '../data/models/credit_card.dart';
import '../data/models/wallet.dart';

class WalletCard extends StatefulWidget {
  const WalletCard({
    super.key,
    required this.account,
    this.onTap,
    this.onEdit,
    this.displayType = WalletCardDisplayType.card,
  });

  final dynamic account;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final WalletCardDisplayType displayType;

  @override
  State<WalletCard> createState() => _WalletCardState();
}

class _WalletCardState extends State<WalletCard> {
  Future<void> _handleToggle() async {
    final bool currentStatus = widget.account.showBalance;

    final isar = GetIt.I<Isar>();

    await isar.writeTxn(() async {
      widget.account.showBalance = !currentStatus;

      if (widget.account is Wallet) {
        await isar.wallets.put(widget.account);
      } else if (widget.account is CreditCard) {
        await isar.creditCards.put(widget.account);
      }
    });

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final isHero = widget.displayType == WalletCardDisplayType.hero;

    final name = account.name;

    double balance = account.balance;
    if (account is CreditCard) {
      balance = account.balance - account.statementBalance;
    }

    final typeLabel = account is Wallet
        ? account.type.label
        : "•••• ${account.lastFourDigits}";

    final icon = account is Wallet
        ? account.type.icon
        : HugeIcons.strokeRoundedCreditCard;

    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(isHero ? 20 : 16),
      child: Container(
        width: isHero ? double.infinity : 180,
        padding: EdgeInsets.all(isHero ? 24 : 16),
        decoration: BoxDecoration(
          color: LynxTheme.card,
          borderRadius: BorderRadius.circular(isHero ? 20 : 16),
          border: Border.all(color: LynxTheme.border.withValues(alpha: 0.5)),
        ),
        child: isHero
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Current Balance",
                    style: TextStyle(
                      fontSize: 13,
                      color: LynxTheme.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          account.showBalance
                              ? "₱ ${NumberUtils.currencyFormatter(balance)}"
                              : "••••••••••••",
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      InkWell(
                        onTap: _handleToggle,
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: HugeIcon(
                            icon: account.showBalance
                                ? HugeIcons.strokeRoundedView
                                : HugeIcons.strokeRoundedViewOff,
                            size: 18,
                            color: LynxTheme.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              typeLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                color: LynxTheme.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      HugeIcon(
                        icon: icon,
                        size: 28,
                        color: LynxTheme.primary.withValues(alpha: 0.9),
                      ),
                    ],
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Balance",
                    style: TextStyle(
                      fontSize: 12,
                      color: LynxTheme.mutedForeground,
                    ),
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          account.showBalance
                              ? "₱ ${NumberUtils.currencyFormatter(balance)}"
                              : "••••••••",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: _handleToggle,
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: HugeIcon(
                            icon: account.showBalance
                                ? HugeIcons.strokeRoundedView
                                : HugeIcons.strokeRoundedViewOff,
                            size: 15,
                            color: LynxTheme.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              typeLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                color: LynxTheme.mutedForeground,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      HugeIcon(
                        icon: icon,
                        size: 20,
                        color: LynxTheme.primary.withValues(alpha: 0.8),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
