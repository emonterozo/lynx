import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import '../core/services/transaction_service.dart';
import '../core/theme.dart';
import '../core/utils/cycle_utils.dart';
import '../core/utils/number_utils.dart';
import '../data/models/budget.dart';
import '../data/models/transaction.dart';
import '../presentation/models/transaction_with_source.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_date_picker_field.dart';
import '../widgets/transaction_card.dart';

final DateFormat dateFormat = DateFormat('MMM dd yyyy');

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: LynxTheme.mutedForeground),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class BudgetScreen extends StatefulWidget {
  final Id? budgetId;
  const BudgetScreen({super.key, required this.budgetId});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _isar = Isar.getInstance()!;
  Budget? budget;
  DateTime? selectedDate;
  DateTime? cycleStart;
  DateTime? cycleEnd;
  final List<TransactionWithSource> transactions = [];
  final List<TransactionWithSource> allTransactions = [];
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
    final budgetData = await _isar.budgets.get(widget.budgetId!);

    if (budgetData != null) {
      final now = DateTime.now();

      final cycle = CycleUtils.getCycleRange(
        baseDate: budgetData.startDate,
        now: now,
        cycleType: budgetData.cycleType,
      );

      setState(() {
        budget = budgetData;
        cycleStart = cycle['start']!;
        cycleEnd = cycle['end']!;
      });

      await _loadMore();
    }
  }

  Future<List<TransactionWithSource>> _fetchTransactions({
    required DateTime start,
    required DateTime end,
  }) async {
    final data = await _isar.transactions
        .filter()
        .typeEqualTo(budget!.type)
        .and()
        .dateBetween(start, end)
        .sortByDateDesc()
        .offset(offset)
        .limit(limit)
        .findAll();

    return Future.wait(
      data.map((t) async {
        final sourceName = await TransactionService(
          _isar,
        ).getSourceName(sourceType: t.sourceType, sourceId: t.sourceId);

        return TransactionWithSource(transaction: t, sourceName: sourceName);
      }),
    );
  }

  Future<void> _loadMore() async {
    if (isLoading || !hasMore || budget == null) return;

    setState(() => isLoading = true);

    final selectedStart = selectedDate != null
        ? CycleUtils.startOfDay(selectedDate!)
        : cycleStart!;

    final selectedEnd = selectedDate != null
        ? CycleUtils.endOfDay(selectedDate!)
        : cycleEnd!;

    final allEnriched = await _fetchTransactions(
      start: cycleStart!,
      end: cycleEnd!,
    );

    final enriched = await _fetchTransactions(
      start: selectedStart,
      end: selectedEnd,
    );

    setState(() {
      allTransactions.addAll(allEnriched);
      transactions.addAll(enriched);

      offset += enriched.length;

      isLoading = false;
      if (enriched.length < limit) hasMore = false;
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

  Future<void> _deleteBudget() async {
    await _isar.writeTxn(() async {
      await _isar.budgets.delete(budget!.id);
    });

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LynxTheme.background,
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(title: "Budget Details"),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              if (budget != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: LynxTheme.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LynxTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  budget!.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  "${dateFormat.format(cycleStart!)} - ${dateFormat.format(cycleEnd!)}",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: LynxTheme.mutedForeground,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: HugeIcon(
                              icon: HugeIcons.strokeRoundedDelete01,
                            ),
                            color: LynxTheme.error,
                            onPressed: _deleteBudget,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoTile(
                              label: "Category",
                              value: budget!.type.label,
                            ),
                          ),
                          Expanded(
                            child: _InfoTile(
                              label: "Cycle",
                              value: budget!.cycleType.label,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoTile(
                              label: "Limit",
                              value:
                                  "₱${NumberUtils.currencyFormatter(budget!.limitAmount)}",
                            ),
                          ),
                          Expanded(
                            child: _InfoTile(
                              label: "Started",
                              value: dateFormat.format(budget!.startDate),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Builder(
                        builder: (_) {
                          final spentAmount = allTransactions.fold<double>(
                            0,
                            (sum, item) => sum + item.transaction.amount,
                          );

                          final remaining = budget!.limitAmount - spentAmount;

                          final progress = budget!.limitAmount > 0
                              ? (spentAmount / budget!.limitAmount).clamp(
                                  0.0,
                                  1.0,
                                )
                              : 0.0;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Spent",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: LynxTheme.mutedForeground,
                                        ),
                                      ),
                                      Text(
                                        "₱${NumberUtils.currencyFormatter(spentAmount)}",
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),

                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        remaining >= 0
                                            ? "Remaining"
                                            : "Over Budget",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: LynxTheme.mutedForeground,
                                        ),
                                      ),
                                      Text(
                                        "₱${NumberUtils.currencyFormatter(remaining.abs())}",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: remaining >= 0
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 8,
                                  backgroundColor: LynxTheme.mutedForeground
                                      .withValues(alpha: 0.15),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    progress >= 1
                                        ? Colors.red
                                        : LynxTheme.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  "${(progress * 100).toStringAsFixed(0)}%",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: LynxTheme.mutedForeground,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              if (cycleStart != null && cycleEnd != null) ...[
                CustomDatePickerField(
                  hint: "Select date to filter transactions",
                  includeTime: false,
                  showClearButton: true,
                  value: selectedDate,
                  firstDate: cycleStart,
                  lastDate: cycleEnd,
                  onChanged: (DateTime? date) {
                    setState(() {
                      selectedDate = date;
                    });

                    _resetPagination();
                    _loadMore();
                  },
                ),
              ],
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
                                  : "No transactions yet\nfor this budget.",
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
