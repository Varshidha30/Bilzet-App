import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/splash_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../billing/new_invoice.dart';
import '../../billing/pickers.dart';
import '../../billing/preview.dart';

// Customer feature screens
import '../../features/customers/screens/customer_list_screen.dart';
import '../../features/customers/screens/add_edit_customer_screen.dart';
import '../../features/customers/screens/customer_detail_screen.dart';
import '../../features/customers/screens/customer_picker_screen.dart';
import '../../features/customers/providers/customer_provider.dart';

// Invoice feature screens
import '../../features/invoices/screens/invoice_history_screen.dart';
import '../../features/invoices/screens/invoice_detail_screen.dart';

// Expenses & Reports (Module 3)
import '../../features/expenses/screens/expenses_dashboard_screen.dart';
import '../../features/expenses/screens/add_edit_expense_screen.dart';
import '../../features/expenses/screens/expense_detail_screen.dart';
import '../../features/expenses/screens/expense_list_screen.dart';
import '../../features/expenses/providers/expense_provider.dart';
import '../../features/expenses/reports/sales_report_screen.dart';
import '../../features/expenses/reports/expense_report_screen.dart';
import '../../features/expenses/reports/sales_minus_expenses_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),

    // ── Billing (Module 2) ───────────────────────────────────────
    GoRoute(
      path: '/invoice',
      builder: (context, state) => const NewInvoiceScreen(),
    ),
    GoRoute(
      path: '/customers',
      builder: (context, state) => const CustomerPicker(),
    ),
    GoRoute(
      path: '/products',
      builder: (context, state) => const ProductPicker(),
    ),
    GoRoute(
      path: '/preview',
      builder: (context, state) => const InvoicePreview(),
    ),

    // ── Customer Management ───────────────────────────────────────
    GoRoute(
      path: '/customer-list',
      builder: (context, state) => const CustomerListScreen(),
    ),
    GoRoute(
      path: '/customers/add',
      builder: (context, state) => const AddEditCustomerScreen(),
    ),
    GoRoute(
      path: '/customers/:id/edit',
      builder: (context, state) =>
          _CustomerEditWrapper(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/customers/:id',
      builder: (context, state) =>
          CustomerDetailScreen(customerId: state.pathParameters['id']!),
    ),
    // Customer picker used from billing flow (returns CustomerModel? via pop)
    GoRoute(
      path: '/billing/pick-customer',
      builder: (context, state) => const CustomerPickerScreen(),
    ),

    // ── Invoice History ────────────────────────────────────────────
    GoRoute(
      path: '/invoice-history',
      builder: (context, state) => const InvoiceHistoryScreen(),
    ),
    GoRoute(
      path: '/invoices/:id',
      builder: (context, state) =>
          InvoiceDetailScreen(invoiceId: state.pathParameters['id']!),
    ),

    // ── Expenses & Reports (Module 3) ──────────────────────────────
    GoRoute(
      path: '/expenses',
      builder: (context, state) => const ExpensesDashboardScreen(),
    ),
    GoRoute(
      path: '/expenses/add',
      builder: (context, state) => const AddEditExpenseScreen(),
    ),
    // edit must come before :id to avoid conflict
    GoRoute(
      path: '/expenses/:id/edit',
      builder: (context, state) =>
          _ExpenseEditWrapper(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/expenses/:id',
      builder: (context, state) =>
          ExpenseDetailScreen(expenseId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/expense-list',
      builder: (context, state) => const ExpenseListScreen(),
    ),
    GoRoute(
      path: '/reports/sales',
      builder: (context, state) => const SalesReportScreen(),
    ),
    GoRoute(
      path: '/reports/expenses',
      builder: (context, state) => const ExpenseReportScreen(),
    ),
    GoRoute(
      path: '/reports/sales-minus-expenses',
      builder: (context, state) => const SalesMinusExpensesScreen(),
    ),
  ],
);

/// Thin wrapper to load the customer from provider before passing to edit screen.
class _CustomerEditWrapper extends ConsumerWidget {
  const _CustomerEditWrapper({required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer =
        ref.watch(customerProvider).where((c) => c.id == id).firstOrNull;
    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Customer')),
        body: const Center(child: Text('Customer not found.')),
      );
    }
    return AddEditCustomerScreen(existingCustomer: customer);
  }
}

/// Thin wrapper to load an expense before passing to edit screen.
class _ExpenseEditWrapper extends ConsumerWidget {
  const _ExpenseEditWrapper({required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expense =
        ref.watch(expenseProvider).where((e) => e.id == id).firstOrNull;
    if (expense == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Expense')),
        body: const Center(child: Text('Expense not found.')),
      );
    }
    return AddEditExpenseScreen(existing: expense);
  }
}
