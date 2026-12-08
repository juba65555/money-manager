import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'data/database/database_helper.dart';
import 'presentation/providers/accounts_provider.dart';
import 'presentation/providers/budgets_provider.dart';
import 'presentation/providers/categories_provider.dart';
import 'presentation/providers/profiles_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/transactions_provider.dart';
import 'presentation/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // قبل إنشاء أي مزوّد: حدّد قاعدة بيانات الملف الشخصي المستخدم آخر مرة،
  // حتى لا تحمّل المزوّدات بيانات الملف الافتراضي ثم تتبدل بعدها.
  // (قبل الإصلاح كان التطبيق يفتح دائماً على بيانات «توت» أولاً حتى لو
  // كان المستخدم على تبويب شخص آخر)
  try {
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getString('current_profile_id') ?? 'profile_me';
    await DatabaseHelper.instance.setProfile(currentId);
  } catch (_) {
    // تعذّرت القراءة: نستخدم الملف الافتراضي
  }
  runApp(const MoneyManagerApp());
}

class MoneyManagerApp extends StatelessWidget {
  const MoneyManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // الملفات الشخصية أولاً: تحدد قاعدة البيانات قبل تحميل باقي المزوّدات
        ChangeNotifierProvider(create: (_) => ProfilesProvider()),
        ChangeNotifierProvider(create: (_) => TransactionsProvider()),
        ChangeNotifierProvider(create: (_) => AccountsProvider()),
        ChangeNotifierProvider(create: (_) => CategoriesProvider()),
        ChangeNotifierProvider(create: (_) => BudgetsProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      // themeMode يُقرأ من SettingsProvider فيُطبَّق الوضع الليلي/النهاري
      // المختار من الإعدادات بدل اتباع الهاتف دائماً
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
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
          themeMode: settings.themeMode,

          home: const HomeScreen(),
        ),
      ),
    );
  }
}
