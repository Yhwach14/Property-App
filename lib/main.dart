import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/auth_event.dart';
import 'bloc/category_bloc.dart';
import 'bloc/favorites_bloc.dart';
import 'bloc/favorites_event.dart';
import 'bloc/theme_bloc.dart';
import 'bloc/theme_state.dart';
import 'bloc/properties_bloc.dart';
import 'bloc/properties_event.dart';
import 'core/auth_storage.dart';
import 'core/favorites_storage.dart';
import 'core/properties_repository.dart';
import 'screens/taps.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => CategoryBloc()),
        BlocProvider(create: (context) => ThemeBloc()),
        BlocProvider(
          create: (context) =>
              FavoritesBloc(FavoritesStorage())..add(LoadFavoritesEvent()),
        ),
        BlocProvider(
          create: (context) =>
              PropertiesBloc(PropertiesRepository())
                ..add(LoadPropertiesEvent()),
        ),
        BlocProvider(
          create: (context) => AuthBloc(AuthStorage())..add(AppStarted()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Hotel Booking App',
          themeMode: state.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: const ColorScheme(
              brightness: Brightness.light,
              primary: Colors.black,
              onPrimary: Colors.white,
              primaryContainer: Color(0xFFE8E8E8),
              onPrimaryContainer: Colors.black,
              secondary: Colors.black,
              onSecondary: Colors.white,
              secondaryContainer: Color(0xFFEEEEEE),
              onSecondaryContainer: Colors.black,
              tertiary: Colors.black,
              onTertiary: Colors.white,
              tertiaryContainer: Color(0xFFEEEEEE),
              onTertiaryContainer: Colors.black,
              error: Color(0xFFB00020),
              onError: Colors.white,
              errorContainer: Color(0xFFFFDAD6),
              onErrorContainer: Color(0xFF410002),
              surface: Colors.white,
              onSurface: Colors.black,
              surfaceContainerHighest: Color(0xFFF2F2F2),
              onSurfaceVariant: Color(0xFF444444),
              outline: Color(0xFFBDBDBD),
              outlineVariant: Color(0xFFE0E0E0),
              shadow: Colors.black,
              scrim: Colors.black,
              inverseSurface: Colors.black,
              onInverseSurface: Colors.white,
              inversePrimary: Colors.white,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: const ColorScheme(
              brightness: Brightness.dark,
              primary: Colors.white,
              onPrimary: Colors.black,
              primaryContainer: Color(0xFF2C2C2C),
              onPrimaryContainer: Colors.white,
              secondary: Colors.white,
              onSecondary: Colors.black,
              secondaryContainer: Color(0xFF2C2C2C),
              onSecondaryContainer: Colors.white,
              tertiary: Colors.white,
              onTertiary: Colors.black,
              tertiaryContainer: Color(0xFF2C2C2C),
              onTertiaryContainer: Colors.white,
              error: Color(0xFFCF6679),
              onError: Colors.black,
              errorContainer: Color(0xFF8C1D18),
              onErrorContainer: Color(0xFFF9DEDC),
              surface: Colors.black,
              onSurface: Colors.white,
              surfaceContainerHighest: Color(0xFF1C1C1C),
              onSurfaceVariant: Color(0xFFBBBBBB),
              outline: Color(0xFF444444),
              outlineVariant: Color(0xFF2C2C2C),
              shadow: Colors.black,
              scrim: Colors.black,
              inverseSurface: Colors.white,
              onInverseSurface: Colors.black,
              inversePrimary: Colors.black,
            ),
          ),
          home: const Tapscreen(),
        );
      },
    );
  }
}
