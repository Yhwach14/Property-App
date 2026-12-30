import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import '../bloc/category_state.dart';
import '../bloc/properties_bloc.dart';
import '../bloc/properties_event.dart';
import '../bloc/properties_state.dart';
import '../bloc/favorites_bloc.dart';
import '../bloc/favorites_event.dart';
import '../bloc/favorites_state.dart';
import '../models/category.dart';
import '../widgets/property_hero_card.dart';
import 'property_detail.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<PropertiesBloc, PropertiesState>(
        builder: (context, propertiesState) {
          return BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, categoryState) {
              if (propertiesState.status == PropertiesStatus.loading ||
                  propertiesState.status == PropertiesStatus.initial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (propertiesState.status == PropertiesStatus.failure) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          propertiesState.errorMessage ??
                              'Something went wrong',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => context.read<PropertiesBloc>().add(
                            LoadPropertiesEvent(),
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final selected = categoryState.selectedCategoryIds;
              final displayedProperties = selected.isEmpty
                  ? propertiesState.properties
                  : propertiesState.properties
                        .where((p) => selected.contains(p.categoryId))
                        .toList();

              return ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  16 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Row(
                    children: [
                      Text(
                        'Available Listings',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.read<CategoryBloc>().add(
                          ClearAllFiltersEvent(),
                        ),
                        child: const Text('Clear filters'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected = selected.contains(category.id);
                        final colorScheme = Theme.of(context).colorScheme;
                        return FilterChip(
                          selected: isSelected,
                          showCheckmark: false,
                          avatar: Icon(
                            category.icon,
                            size: 16,
                            color: isSelected
                                ? colorScheme.onInverseSurface
                                : colorScheme.onSurfaceVariant,
                          ),
                          label: Text(category.title),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? colorScheme.onInverseSurface
                                : colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          selectedColor: colorScheme.inverseSurface,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          onSelected: (_) {
                            context.read<CategoryBloc>().add(
                              ToggleCategoryFilterEvent(category.id),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (displayedProperties.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Text('No listings found for selected filters'),
                      ),
                    )
                  else
                    ...displayedProperties.map((property) {
                      return BlocBuilder<FavoritesBloc, FavoritesState>(
                        builder: (context, favState) {
                          return PropertyHeroCard(
                            property: property,
                            isFavorite: favState.isFavorite(property.id),
                            onFavorite: () {
                              context.read<FavoritesBloc>().add(
                                ToggleFavoriteEvent(property.id),
                              );
                            },
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PropertyDetailScreen(
                                    propertyId: property.id,
                                    heroTitle: property.title,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
