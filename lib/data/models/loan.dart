import 'package:isar/isar.dart';
import '../../core/enums/app_enums.dart';

part 'loan.g.dart';

@collection
class Loan {
  Id id = Isar.autoIncrement;

  int? creditCardId;

  late String title;
  late double totalAmount;
  late double remainingBalance;

  late int totalInstallments;
  late int completedInstallments;
  late double monthlyPayment;
  late DateTime nextDueDate;

  @Enumerated(EnumType.name)
  late LoanType type;

  late bool isActive;

  Loan();

  factory Loan.create({
    int? creditCardId,
    required String title,
    required double totalAmount,
    required double remainingBalance,
    required int totalInstallments,
    required int completedInstallments,
    required double monthlyPayment,
    required DateTime nextDueDate,
    required LoanType type,
    required bool isActive,
  }) {
    return Loan()
      ..creditCardId = creditCardId
      ..title = title
      ..totalAmount = totalAmount
      ..remainingBalance = remainingBalance
      ..totalInstallments = totalInstallments
      ..completedInstallments = completedInstallments
      ..monthlyPayment = monthlyPayment
      ..nextDueDate = nextDueDate
      ..type = type
      ..isActive = isActive;
  }
}
