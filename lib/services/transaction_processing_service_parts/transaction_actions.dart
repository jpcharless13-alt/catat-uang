// lib/services/transaction_processing_service_parts/transaction_actions.dart
part of 'package:catat_uang/services/transaction_processing_service.dart';

/// Class to handle actions triggered by AI function calls that are not data creation.
class TransactionActions {
  /// Handles navigation to different screens based on AI command.
  static Future<void> handleNavigation(Map<String, dynamic> args) async {
    final String? page = args['page'] as String?;
    if (page == null) return;

    // Use the global navigator key to navigate without a build context.
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    // Ensure we run this on the UI thread.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      switch (page) {
        case 'debt_report_screen':
        case 'halaman_utang_piutang':
          // To navigate to DebtReportScreen, we need the latest data.
          final transactions =
              Hive.box<Transaction>('transactions').values.toList();
          final debtLoans = Hive.box<DebtLoan>('debt_loans').values.toList();
          navigator.push(
            MaterialPageRoute(
              builder: (context) => DebtReportScreen(
                transaksi: transactions,
                debtLoans: debtLoans,
                onUpdate: (updatedTransactions, updatedDebtLoans) {
                  // The screen handles its own updates, but we might need to refresh the caller
                },
              ),
            ),
          );
          break;

        case 'dashboard_screen':
        case 'halaman_utama':
          // Assuming DashboardScreen is accessible from the root or a known route.
          // This example assumes we pop until we are at the root and then push dashboard.
          // This might need adjustment based on your app's navigation stack.
          if (navigator.canPop()) {
            navigator.popUntil((route) => route.isFirst);
          }
          // A more robust solution would be to use named routes.
          // For now, let's assume there's a way to get to the dashboard.
          // If CatatScreen is the main screen, maybe we navigate there.
          navigator.pushReplacement(
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
          break;

        case 'history_screen':
        case 'halaman_riwayat':
          navigator.push(
            MaterialPageRoute(builder: (context) => const CatatScreen()),
          );
          break;

        default:
          // ignore: avoid_print
          print("Navigation failed: Unknown page '$page'");
          break;
      }
    });
  }
}
