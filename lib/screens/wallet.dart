import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import '../core/enums/app_enums.dart';
import '../core/services/transaction_service.dart';
import '../core/theme.dart';
import '../core/utils/cycle_utils.dart';
import '../data/models/transaction.dart';
import '../data/models/wallet.dart';
import '../presentation/models/transaction_with_source.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_date_picker_field.dart';
import '../widgets/transaction_card.dart';
import '../widgets/wallet_card.dart';

final DateFormat dateFormat = DateFormat('MMM dd yyyy');

class WalletScreen extends StatefulWidget {
  final Id? walletId;
  const WalletScreen({super.key, required this.walletId});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _isar = Isar.getInstance()!;
  Wallet? wallet;
  DateTime? selectedDate;
  final List<TransactionWithSource> transactions = [];
  final ScrollController _controller = ScrollController();

  bool isLoading = false;
  bool hasMore = true;
  int offset = 0;
  final int limit = 50;

  @override
  void initState() {
    super.initState();
    _initialize();
    _controller.addListener(() {
      if (_controller.position.pixels >=
              _controller.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final walletData = await _isar.wallets.get(widget.walletId!);

    if (walletData != null) {
      setState(() {
        wallet = walletData;
      });

      await _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (isLoading || !hasMore || wallet == null) return;

    setState(() {
      isLoading = true;
    });

    var query = _isar.transactions.filter().group(
      (q) => q
          .sourceTypeEqualTo(SourceType.wallet)
          .sourceIdEqualTo(wallet!.id)
          .or()
          .destinationTypeEqualTo(SourceType.wallet)
          .destinationIdEqualTo(wallet!.id),
    );

    if (selectedDate != null) {
      final start = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
      );

      final selectedStart = CycleUtils.startOfDay(start);
      final selectedEnd = CycleUtils.endOfDay(start);

      query = query.dateBetween(selectedStart, selectedEnd);
    }

    final transactionData = await query
        .sortByDateDesc()
        .offset(offset)
        .limit(limit)
        .findAll();

    final enriched = await Future.wait(
      transactionData.map((t) async {
        final sourceName = await TransactionService(
          _isar,
        ).getSourceName(sourceType: t.sourceType, sourceId: t.sourceId);

        return TransactionWithSource(transaction: t, sourceName: sourceName);
      }),
    );

    setState(() {
      transactions.addAll(enriched);
      offset += transactionData.length;
      isLoading = false;

      if (transactionData.length < limit) {
        hasMore = false;
      }
    });
  }

  void _resetPagination() {
    setState(() {
      transactions.clear();
      offset = 0;
      hasMore = true;
      isLoading = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) {
        _controller.jumpTo(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LynxTheme.background,
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(title: "Wallet Details"),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              if (wallet != null) ...[
                WalletCard(
                  account: wallet,
                  displayType: WalletCardDisplayType.hero,
                ),
              ],
              const SizedBox(height: 20),
              CustomDatePickerField(
                hint: "Select date to filter transactions",
                includeTime: false,
                showClearButton: true,
                value: selectedDate,
                lastDate: DateTime.now(),
                onChanged: (DateTime? date) {
                  setState(() {
                    selectedDate = date;
                  });
                  _resetPagination();
                  _loadMore();
                },
              ),
              const SizedBox(height: 20),
              Expanded(
                child: transactions.isEmpty
                    ? Container(
                        height: 120,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedFileEmpty01,
                              size: 42,
                              color: LynxTheme.mutedForeground,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              selectedDate != null
                                  ? "No transactions found\nfor the selected date."
                                  : "No transactions yet\nfor this wallet.",
                              style: TextStyle(
                                fontSize: 13,
                                color: LynxTheme.mutedForeground,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: _controller,
                        itemCount: transactions.length + (isLoading ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, index) {
                          final transaction = transactions[index].transaction;
                          final source = transactions[index].sourceName;
                          return TransactionCard(
                            transactionFlowType: transaction.flowType,
                            transactionId: transaction.id,
                            transactionType: transaction.type,
                            transactionNote: transaction.note,
                            transactionSource: source,
                            amount: transaction.amount,
                            transactionFee: transaction.fee ?? 0,
                            date: transaction.date,
                            walletSource: wallet!.name,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
