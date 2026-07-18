// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'platform_stub.dart' if (dart.library.io) 'platform_io.dart';

import 'models/transaction_model.dart';
import 'models/budget_model.dart';
import 'models/financial_goal_model.dart';
import 'models/account_model.dart';
import 'models/recurring_transaction_model.dart';
import 'models/debt_loan_model.dart';
import 'models/category_model.dart';
import 'models/feedback_entry_model.dart';
import 'models/safe_balance_model.dart';
import 'models/tag_model.dart';
import 'models/persona_model.dart';
import 'models/book_model.dart';
import 'models/category_group_model.dart';
import 'models/wishlist_model.dart';
import 'models/goal_record_model.dart';

import 'services/notification_service.dart';
import 'services/smart_notification_service.dart';
import 'services/persona_inference_service.dart';
import 'services/biometric_service.dart';
import 'services/theme_service.dart';
import 'services/locale_service.dart';
import 'utils/error_handler.dart';
import 'utils/app_theme.dart';
import 'screens/main_scaffold.dart';
import 'l10n/app_localizations.dart';

import 'screens/catat_screen.dart';
import 'screens/debt_detail_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/saldo_aman_screen.dart';
import 'screens/onboarding_wizard_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/budget_screen.dart';
import 'screens/financial_goals_screen.dart';
import 'screens/wishlist_screen.dart';
import 'screens/transaction_list_screen.dart';
import 'screens/settings_screen.dart';
import 'services/auth_service.dart';

// Global navigator key untuk navigasi dari luar context widget
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> alarmCallback() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(BudgetAdapter());
    Hive.registerAdapter(FinancialGoalAdapter());
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(RecurringTransactionAdapter());
    Hive.registerAdapter(DebtLoanAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(FeedbackEntryAdapter());
    Hive.registerAdapter(SaldoAmanConfigAdapter());
    Hive.registerAdapter(TagihanAdapter());
    Hive.registerAdapter(TagAdapter());
    Hive.registerAdapter(UserPersonaAdapter());
    Hive.registerAdapter(AccountBookAdapter());
    Hive.registerAdapter(CategoryGroupAdapter());
    Hive.registerAdapter(WishlistAdapter());
    Hive.registerAdapter(GoalRecordAdapter());

    await Hive.openBox<Transaction>('transactions');
    await Hive.openBox<DebtLoan>('debt_loans');
    await Hive.openBox<Account>('accounts');
    await Hive.openBox<Category>('categories');
    await Hive.openBox<Budget>('budgets');
    await Hive.openBox<FinancialGoal>('goals');
    await Hive.openBox<RecurringTransaction>('recurring_transactions');
    await Hive.openBox('settings');
    await Hive.openBox<SaldoAmanConfig>('saldo_aman');
    await Hive.openBox<AccountBook>('account_books');
    await Hive.openBox<Tag>('tags');
    await Hive.openBox<Wishlist>('wishlists');
    await Hive.openBox<GoalRecord>('goal_records');

    await SmartNotificationService.checkAllTriggers();
    await PersonaInferenceService.runInferenceChecks();
  } catch (e) {
    // ignore
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi global error handler
  ErrorHandler.init();

  if (!kIsWeb) {
    // Don't await - let it initialize in background to avoid ANR
    initializeAlarmManager().catchError((_) {});
  }
  runApp(MyApp(initFuture: appInit()));
}

Future<void> appInit() async {
  await NotificationService().init();
  await dotenv.load(fileName: ".env");
  await initializeDateFormatting('id_ID', null);
  await Hive.initFlutter();

  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(BudgetAdapter());
  Hive.registerAdapter(FinancialGoalAdapter());
  Hive.registerAdapter(AccountAdapter());
  Hive.registerAdapter(RecurringTransactionAdapter());
  Hive.registerAdapter(DebtLoanAdapter());
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(FeedbackEntryAdapter());
  Hive.registerAdapter(SaldoAmanConfigAdapter());
  Hive.registerAdapter(TagihanAdapter());
  Hive.registerAdapter(TagAdapter());
  Hive.registerAdapter(UserPersonaAdapter());
  Hive.registerAdapter(AccountBookAdapter());
  Hive.registerAdapter(CategoryGroupAdapter());
  Hive.registerAdapter(WishlistAdapter());
  Hive.registerAdapter(GoalRecordAdapter());

  await Hive.openBox<Transaction>('transactions');
  await Hive.openBox<Budget>('budgets');
  await Hive.openBox<FinancialGoal>('goals');
  await Hive.openBox<Account>('accounts');
  await Hive.openBox<RecurringTransaction>('recurring_transactions');
  await Hive.openBox<DebtLoan>('debt_loans');
  await Hive.openBox<Category>('categories');
  await Hive.openBox<FeedbackEntry>('feedback_entries');
  await Hive.openBox('settings');
  await Hive.openBox<SaldoAmanConfig>('saldo_aman');
  await Hive.openBox<AccountBook>('account_books');
  await Hive.openBox<Tag>('tags');
  await Hive.openBox<Wishlist>('wishlists');
  await Hive.openBox<GoalRecord>('goal_records');

  // Inisialisasi theme & locale service
  await ThemeService.init();
  await LocaleService.init();
}

class MyApp extends StatefulWidget {
  final Future<void> initFuture;
  const MyApp({super.key, required this.initFuture});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isLocked = false;
  bool _lockChecked = false;

  @override
  void initState() {
    super.initState();
    _configureSelectNotificationSubject();

    // Jalankan penjadwalan dan pengecekan setelah frame pertama agar tidak menahan splash
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (isAndroidPlatform) {
        // Don't await - let it run in background to avoid ANR
        schedulePeriodicAlarm().catchError((_) {});
      }
      // Pastikan inisialisasi selesai agar Hive box sudah terbuka sebelum pengecekan
      try {
        await widget.initFuture;
      } catch (_) {}
      // Cek lock status
      _checkLockStatus();
      // Fire-and-forget checks agar UI tidak tertahan
      Future.microtask(() => SmartNotificationService.checkAllTriggers());
      Future.microtask(() => PersonaInferenceService.runInferenceChecks());
    });
  }

  Future<void> _checkLockStatus() async {
    final lockActive = await BiometricService.isLockActive();
    if (mounted) {
      setState(() {
        _isLocked = lockActive;
        _lockChecked = true;
      });
    }
  }

  void _configureSelectNotificationSubject() {
    selectNotificationStream.stream.listen((String? payload) async {
      if (payload != null) {
        final parts = payload.split(':');
        if (parts.length == 2 && parts[0] == 'debt_detail_screen') {
          final debtId = parts[1];
          final transactions =
              Hive.box<Transaction>('transactions').values.toList();
          navigatorKey.currentState?.push(MaterialPageRoute(
            builder: (_) => DebtDetailScreen(
              debtLoanId: debtId,
              allTransactions: transactions,
            ),
          ));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeNotifier,
      builder: (context, themeMode, _) {
        return ValueListenableBuilder<Locale>(
          valueListenable: LocaleService.localeNotifier,
          builder: (context, locale, _) {
            return MaterialApp(
              title: 'Catat Uang',
              navigatorKey: navigatorKey,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: const [
                Locale('id', 'ID'),
                Locale('en', 'US'),
              ],
              routes: {
                '/welcome': (context) => const WelcomeScreen(),
                '/home': (context) => const MainScaffold(),
                '/login': (context) => const LoginScreen(),
                '/register': (context) => const RegisterScreen(),
                '/saldo-aman': (context) => const SaldoAmanScreen(),
                '/onboarding': (context) => const OnboardingWizardScreen(),
                '/dashboard': (context) => const MainScaffold(),
                '/calendar': (context) => const CalendarScreen(),
                '/statistics': (context) => const StatisticsScreen(),
                '/wallet': (context) => const WalletScreen(),
                '/budget': (context) => const BudgetScreen(),
                '/goals': (context) => const FinancialGoalsScreen(),
                '/wishlist': (context) => const WishlistScreen(),
                '/transactions': (context) => const TransactionListScreen(),
                '/settings': (context) => const SettingsScreen(),
                '/catat': (context) => const CatatScreen(),
              },
              home: _buildHome(),
            );
          },
        );
      },
    );
  }

  Widget _buildHome() {
    // Tampilkan lock screen jika lock aktif dan belum terbuka
    if (_lockChecked && _isLocked) {
      return LockScreen(
        onUnlocked: () {
          setState(() => _isLocked = false);
        },
      );
    }

    return FutureBuilder<void>(
      future: widget.initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return FutureBuilder<bool>(
            future: AuthService.isLoggedIn(),
            builder: (context, authSnapshot) {
              if (authSnapshot.connectionState == ConnectionState.done) {
                if (authSnapshot.data == true) {
                  final settingsBox = Hive.box('settings');
                  final hasCompletedOnboarding = settingsBox.get(
                      'hasCompletedOnboarding',
                      defaultValue: false);
                  if (!hasCompletedOnboarding) {
                    return const OnboardingWizardScreen();
                  }
                  return const MainScaffold();
                }
                return const WelcomeScreen();
              }
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            },
          );
        }
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
