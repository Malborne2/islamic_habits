import 'screens/loading_screen.dart';
import 'package:islamic_habits/l10n/generated/app_localizations.dart';
import 'package:islamic_habits/utility/bloc/bloc.dart';
import 'package:islamic_habits/utility/language_settings.dart';
import 'package:islamic_habits/utility/numeral_settings.dart';
import 'package:islamic_habits/utility/route_observer.dart';
import 'package:islamic_habits/utility/Themes/app_themes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LanguageSettings.load();
  await NumeralSettings.load();
  // The azkar text comes from MIT-licensed datasets; show their notices with
  // the other licences.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['azkar text'],
        await rootBundle.loadString('assets/azkar/LICENSES.txt'));
  });
  runApp(IslamicHabits());
}

class IslamicHabits extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ThemeBloc(),
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: _buildWithTheme,
      ),
    );
  }

  Widget _buildWithTheme(BuildContext context, ThemeState state) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: LanguageSettings.localeNotifier,
      builder: (context, locale, _) {
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          navigatorObservers: [appRouteObserver, appPageObserver],
          home: LoadingScreen(),
          theme: appThemeData['PurpleLight'],
          darkTheme: appThemeData['PurpleDark'],
          themeMode: state.mode,
          locale: locale,
          supportedLocales: kSupportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        );
      },
    );
  }
}
