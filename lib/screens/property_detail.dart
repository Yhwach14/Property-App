import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/property_detail_bloc.dart';
import '../bloc/property_detail_event.dart';
import '../bloc/property_detail_state.dart';
import '../bloc/theme_bloc.dart';
import '../core/properties_repository.dart';
import '../models/property.dart';

class PropertyDetailScreen extends StatelessWidget {
  final String propertyId;
  final String? heroTitle;

  const PropertyDetailScreen({
    super.key,
    required this.propertyId,
    this.heroTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PropertyDetailBloc(PropertiesRepository())
            ..add(LoadPropertyDetailEvent(propertyId)),
      child: BlocBuilder<PropertyDetailBloc, PropertyDetailState>(
        builder: (context, state) {
          if (state.status == PropertyDetailStatus.loading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state.status == PropertyDetailStatus.failure) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    state.errorMessage ?? 'Something went wrong',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }

          final property = state.property!;
          return _PropertyDetailView(property: property);
        },
      ),
    );
  }
}

class _PropertyDetailView extends StatelessWidget {
  final PropertyDetail property;
  const _PropertyDetailView({required this.property});

  @override
  Widget build(BuildContext context) {
    final cover = property.coverImage;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Full-screen background image ──────────────────────────────
          Positioned.fill(
            child: cover != null
                ? Image.network(
                    cover.url,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: Colors.grey[900],
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 64,
                        color: Colors.white38,
                      ),
                    ),
                  )
                : Container(color: Colors.grey[900]),
          ),

          // ── Gradient darkening (top + bottom) ────────────────────────
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.15),
                  ],
                  stops: const [0.0, 0.25, 0.60, 1.0],
                ),
              ),
            ),
          ),

          // ── Top overlay: close button ─────────────────────────────────
          Positioned(
            top: topPadding + 8,
            right: 16,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    width: 40,
                    height: 40,
                    color: Colors.black.withValues(alpha: 0.35),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Top overlay: title + location pill ───────────────────────
          Positioned(
            top: topPadding + 8,
            left: 16,
            right: 72,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white70,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              property.address.isNotEmpty
                                  ? property.address
                                  : property.city,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Bottom sheet card ─────────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomCard(property: property),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fixed bottom card — always fully open, scrollable
// ---------------------------------------------------------------------------

class _BottomCard extends StatelessWidget {
  final PropertyDetail property;

  const _BottomCard({required this.property});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeBloc>().state.isDarkMode;

    final cardBg = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? const Color(0xFF9E9E9E) : Colors.black54;
    final chipBg = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F2);
    final chipBorder = isDark
        ? const Color(0xFF3A3A3C)
        : const Color(0xFFE0E0E0);
    final chipText = isDark ? Colors.white70 : Colors.black87;
    final iconColor = isDark ? Colors.white54 : Colors.black45;
    final copyColor = isDark ? Colors.white38 : Colors.black26;
    final handleColor = isDark ? const Color(0xFF555555) : Colors.grey.shade300;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // drag handle indicator
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: handleColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            // price + stat chips
            Row(
              children: [
                Text(
                  property.priceLabel,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                const Spacer(),
                _InfoChip(
                  icon: Icons.bed_outlined,
                  label: '${property.bedrooms}',
                  bg: chipBg,
                  iconColor: iconColor,
                  textColor: textSecondary,
                ),
                const SizedBox(width: 6),
                _InfoChip(
                  icon: Icons.bathtub_outlined,
                  label: '${property.bathrooms}',
                  bg: chipBg,
                  iconColor: iconColor,
                  textColor: textSecondary,
                ),
                const SizedBox(width: 6),
                _InfoChip(
                  icon: Icons.people_outline,
                  label: '${property.maxGuests}',
                  bg: chipBg,
                  iconColor: iconColor,
                  textColor: textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Description
            Text(
              'About this place',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              property.description,
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
                height: 1.55,
              ),
            ),
            // Amenities
            if (property.amenities.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Amenities',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: property.amenities
                    .map(
                      (a) => _AmenityPill(
                        name: a.name,
                        bg: chipBg,
                        border: chipBorder,
                        textColor: chipText,
                      ),
                    )
                    .toList(),
              ),
            ],
            // Contact
            const SizedBox(height: 24),
            Text(
              'Contact',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _ContactRow(
              icon: Icons.email_outlined,
              value: property.contactEmail,
              bg: chipBg,
              textColor: textSecondary,
              iconColor: iconColor,
              copyColor: copyColor,
              onCopy: () {
                Clipboard.setData(ClipboardData(text: property.contactEmail));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Email copied')));
              },
            ),
            if (property.contactPhone != null) ...[
              const SizedBox(height: 8),
              _ContactRow(
                icon: Icons.phone_outlined,
                value: property.contactPhone!,
                bg: chipBg,
                textColor: textSecondary,
                iconColor: iconColor,
                copyColor: copyColor,
                onCopy: () {
                  Clipboard.setData(
                    ClipboardData(text: property.contactPhone!),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Phone number copied')),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small widgets
// ---------------------------------------------------------------------------

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color iconColor;
  final Color textColor;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.bg,
    required this.iconColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: iconColor),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 12, color: textColor)),
        ],
      ),
    );
  }
}

class _AmenityPill extends StatelessWidget {
  final String name;
  final Color bg;
  final Color border;
  final Color textColor;

  const _AmenityPill({
    required this.name,
    required this.bg,
    required this.border,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(name, style: TextStyle(fontSize: 12, color: textColor)),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color bg;
  final Color textColor;
  final Color iconColor;
  final Color copyColor;
  final VoidCallback onCopy;

  const _ContactRow({
    required this.icon,
    required this.value,
    required this.bg,
    required this.textColor,
    required this.iconColor,
    required this.copyColor,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, color: textColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: onCopy,
            child: Icon(Icons.copy_outlined, size: 16, color: copyColor),
          ),
        ],
      ),
    );
  }
}
