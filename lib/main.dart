import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'presentation/providers/accounts_provider.dart';
import 'presentation/providers/budgets_provider.dart';
import 'presentation/providers/categories_provider.dart';
import 'presentation/providers/profiles_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/transactions_provider.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  runApp(const MoneyManagerApp());
}

class MoneyManagerApp extends StatelessWidget {
  const MoneyManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // الخطوة 2: TransactionsProvider هو المصدر الوحيد للمعاملات
        // (لوحة التحكم وشاشة المعاملات يقرآن منه)
        // في الخطوات التالية نضيف: AccountsProvider,
        // CategoriesProvider, BudgetProvider, SettingsProvider
        ChangeNotifierProvider(create: (_) => TransactionsProvider()),
        ChangeNotifierProvider(create: (_) => AccountsProvider()),
        ChangeNotifierProvider(create: (_) => CategoriesProvider()),
        ChangeNotifierProvider(create: (_) => BudgetsProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        // الملفات الشخصية أولاً: تحدد قاعدة البيانات قبل تحميل باقي المزوّدات
        ChangeNotifierProvider(create: (_) => ProfilesProvider()),
      ],
      child: MaterialApp(
        title: 'مدير أموالي',
        debugShowCheckedModeBanner: false,

        // ===== العربية RTL =====
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        // ===== الوضع الليلي / النهاري =====
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system, // يتبع إعدادات الهاتف، ويمكن تغييره من الإعدادات لاحقاً

        home: const HomeScreen(),
      ),
    );
  }
}
