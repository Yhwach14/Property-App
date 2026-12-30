import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/capsule_nav_scaffold.dart';
import '../widgets/floating_capsule_nav_bar.dart';
import 'categories.dart';
import 'favorites.dart';
import 'settings.dart';

class Tapscreen extends StatefulWidget {
  const Tapscreen({super.key});

  @override
  State<Tapscreen> createState() {
    return _TapscreenState();
  }
}

class _TapscreenState extends State<Tapscreen> {
  int _selectedPageIndex = 0;

  void _selectPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        return CapsuleNavScaffold(
          currentIndex: _selectedPageIndex,
          onChanged: _selectPage,
          items: [
            const CapsuleNavItem(
              label: 'Home',
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
            ),
            const CapsuleNavItem(
              label: 'Favorites',
              icon: Icons.star_border_rounded,
              activeIcon: Icons.star_rounded,
            ),
            CapsuleNavItem(
              label: 'Settings',
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings,
              child: _SettingsNavAvatar(authState: authState),
            ),
          ],
          body: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _selectedPageIndex,
              children: const [
                CategoriesScreen(),
                FavoritesScreen(),
                SettingsScreen(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsNavAvatar extends StatelessWidget {
  const _SettingsNavAvatar({required this.authState});

  final AuthState authState;

  @override
  Widget build(BuildContext context) {
    final user = authState.user;
    final initial = user != null && user.firstName.isNotEmpty
        ? user.firstName[0].toUpperCase()
        : null;

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.7),
          width: 1.5,
        ),
        color: colorScheme.primary.withValues(alpha: 0.16),
      ),
      alignment: Alignment.center,
      child: initial == null
          ? Icon(
              Icons.person_rounded,
              color: colorScheme.onSurface,
              size: 20,
            )
          : Text(
              initial,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
    );
  }
}
