import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense_model.dart';

// ── Expense state notifier ─────────────────────────────────────────────────

class ExpenseNotifier extends Notifier<List<ExpenseModel>> {
  @override
  List<ExpenseModel> build() => [];

  String _newId() => 'exp_${DateTime.now().millisecondsSinceEpoch}';

  void addExpense(ExpenseModel expense) {
    final toAdd = expense.id.isEmpty
        ? expense.copyWith(id: _newId())
        : expense;
    state = [toAdd, ...state];
  }

  void updateExpense(ExpenseModel updated) {
    state = state.map((e) => e.id == updated.id ? updated : e).toList();
  }

  void deleteExpense(String id) {
    state = state.where((e) => e.id != id).toList();
  }
}

final expenseProvider =
    NotifierProvider<ExpenseNotifier, List<ExpenseModel>>(ExpenseNotifier.new);

// ── Filter state ───────────────────────────────────────────────────────────

class ExpenseFilter {
  const ExpenseFilter({
    this.category,
    this.from,
    this.to,
  });

  final ExpenseCategory? category; // null = All
  final DateTime? from;
  final DateTime? to;

  ExpenseFilter copyWith({
    ExpenseCategory? category,
    DateTime? from,
    DateTime? to,
    bool clearCategory = false,
    bool clearFrom = false,
    bool clearTo = false,
  }) =>
      ExpenseFilter(
        category: clearCategory ? null : (category ?? this.category),
        from: clearFrom ? null : (from ?? this.from),
        to: clearTo ? null : (to ?? this.to),
      );
}

class ExpenseFilterNotifier extends Notifier<ExpenseFilter> {
  @override
  ExpenseFilter build() => const ExpenseFilter();

  void setCategory(ExpenseCategory? cat) =>
      state = state.copyWith(category: cat, clearCategory: cat == null);

  void setDateRange(DateTime? from, DateTime? to) => state = state.copyWith(
        from: from,
        to: to,
        clearFrom: from == null,
        clearTo: to == null,
      );

  void clear() => state = const ExpenseFilter();
}

final expenseFilterProvider =
    NotifierProvider<ExpenseFilterNotifier, ExpenseFilter>(
  ExpenseFilterNotifier.new,
);

final filteredExpensesProvider = Provider<List<ExpenseModel>>((ref) {
  final expenses = ref.watch(expenseProvider);
  final filter = ref.watch(expenseFilterProvider);

  return expenses.where((e) {
    final matchesCat =
        filter.category == null || e.category == filter.category;
    final matchesFrom =
        filter.from == null || !e.date.isBefore(filter.from!);
    final matchesTo = filter.to == null ||
        !e.date.isAfter(filter.to!.add(const Duration(days: 1)));
    return matchesCat && matchesFrom && matchesTo;
  }).toList();
});

// ── Derived computations ───────────────────────────────────────────────────

/// Total expenses (paise) for a list of expense models
int totalExpensesPaise(List<ExpenseModel> expenses) =>
    expenses.fold(0, (sum, e) => sum + e.amountPaise);

/// Category totals map
Map<ExpenseCategory, int> categoryTotals(List<ExpenseModel> expenses) {
  final map = <ExpenseCategory, int>{};
  for (final e in expenses) {
    map[e.category] = (map[e.category] ?? 0) + e.amountPaise;
  }
  return map;
}
