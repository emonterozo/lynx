import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:isar/isar.dart';
import '../core/services/transaction_service.dart';
import '../core/theme.dart';
import '../core/utils/cycle_utils.dart';
import '../data/models/transaction.dart';
import '../presentation/models/transaction_with_source.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_date_picker_field.dart';
import '../widgets/transaction_card.dart';

class Transactions extends StatefulWidget {
  const Transactions({super.key});

  @override
  State<Transactions> createState() => _TransactionsState();
}

class _TransactionsState extends State<Transactions> {
  final Isar _isar = Isar.getInstance()!;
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
    _loadMore();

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

  Future<void> _loadMore() async {
    if (isLoading || !hasMore) return;

    setState(() {
      isLoading = true;
    });

    List<Transaction> transactionData;

    if (selectedDate != null) {
      final start = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
      );

      final selectedStart = CycleUtils.startOfDay(start);
      final selectedEnd = CycleUtils.endOfDay(start);

      transactionData = await _isar.transactions
          .where()
          .dateBetween(selectedStart, selectedEnd)
          .sortByDateDesc()
          .offset(offset)
          .limit(limit)
          .findAll();
    } else {
      transactionData = await _isar.transactions
          .where()
          .sortByDateDesc()
          .offset(offset)
          .limit(limit)
          .findAll();
    }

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
      appBar: CustomAppBar(title: "Transactions"),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CustomDatePickerField(
                hint: "Select date to filter",
                includeTime: false,
                showClearButton: true,
                value: selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 31)),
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
                            const Text(
                              "No transactions found\nfor the selected date.",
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
                            transactionFee: transaction.fee ?? 0,
                            amount: transaction.amount,
                            date: transaction.date,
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
