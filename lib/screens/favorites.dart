import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/favorites_bloc.dart';
import '../bloc/favorites_event.dart';
import '../bloc/favorites_state.dart';
import '../bloc/properties_bloc.dart';
import '../bloc/properties_state.dart';
import '../widgets/property_hero_card.dart';
import 'property_detail.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, favState) {
          return BlocBuilder<PropertiesBloc, PropertiesState>(
            builder: (context, propertiesState) {
              final favorites = propertiesState.properties
                  .where((p) => favState.favoritePropertyIds.contains(p.id))
                  .toList();

              if (favorites.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 72),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.star_border, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          'No favorites added yet',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final property = favorites[index];
                  return PropertyHeroCard(
                    property: property,
                    isFavorite: true,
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
            },
          );
        },
      ),
    );
  }
}
