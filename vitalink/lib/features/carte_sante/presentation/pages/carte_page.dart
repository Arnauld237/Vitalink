import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/carte_structure.dart';

/// Page de la carte géolocalisée des services de santé
/// 
/// Affiche :
/// - La position de l'utilisateur
/// - Les structures sanitaires à proximité
/// - Filtres par type (hôpital, dispensaire, pharmacie)
class CartePage extends StatefulWidget {
  const CartePage({super.key});

  @override
  State<CartePage> createState() => _CartePageState();
}

class _CartePageState extends State<CartePage> {
  final MapController _mapController = MapController();
  LatLng? _currentPosition;
  List<Marker> _markers = [];
  TypeStructure? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _loadStructures();
  }

  void _loadStructures() {
    // TODO: Charger les structures depuis Firestore
    // Structures simulées pour démonstration
    _markers = [
      _buildStructureMarker(
        LatLng(3.8480, 11.5021),
        'Hôpital Central',
        TypeStructure.hopital,
      ),
      _buildStructureMarker(
        LatLng(3.8550, 11.5100),
        'Pharmacie du Centre',
        TypeStructure.pharmacie,
      ),
      _buildStructureMarker(
        LatLng(3.8400, 11.4950),
        'Dispensaire Saint-Paul',
        TypeStructure.dispensaire,
      ),
    ];
  }

  Marker _buildStructureMarker(LatLng position, String name, TypeStructure type) {
    Color color;
    IconData icon;

    switch (type) {
      case TypeStructure.hopital:
        color = AppColors.rouge;
        icon = Icons.local_hospital;
        break;
      case TypeStructure.dispensaire:
        color = AppColors.bleu;
        icon = Icons.medical_services;
        break;
      case TypeStructure.pharmacie:
        color = AppColors.vert;
        icon = Icons.local_pharmacy;
        break;
    }

    return Marker(
      point: position,
      width: 40,
      height: 40,
      child: GestureDetector(
        onTap: () => _showStructureDetails(name, type),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.fondBlanc, size: 20),
        ),
      ),
    );
  }

  void _showStructureDetails(String name, TypeStructure type) {
    showModalBottomSheet(
      context: context,
      builder: (context) => CarteStructure(
        nom: name,
        type: type,
        adresse: 'Adresse de la structure',
        distance: 1.2,
        estOuvert: true,
        horaires: '08:00 - 18:00',
        telephone: '+237 6XX XXX XXX',
        services: const ['Consultation', 'Urgences', 'Laboratoire'],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte des services de santé'),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Rechercher une structure
            },
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Carte
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: LatLng(3.8480, 11.5021), // Yaoundé
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vitalink.app',
              ),
              MarkerLayer(markers: _markers),
            ],
          ),

          // Filtres
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Tous', null, Icons.location_on),
                  const SizedBox(width: 8),
                  _buildFilterChip('Hôpitaux', TypeStructure.hopital, Icons.local_hospital),
                  const SizedBox(width: 8),
                  _buildFilterChip('Dispensaires', TypeStructure.dispensaire, Icons.medical_services),
                  const SizedBox(width: 8),
                  _buildFilterChip('Pharmacies', TypeStructure.pharmacie, Icons.local_pharmacy),
                ],
              ),
            ),
          ),

          // Bouton de localisation
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: () {
                // TODO: Centrer sur la position actuelle
              },
              backgroundColor: AppColors.bleu,
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, TypeStructure? type, IconData icon) {
    final isSelected = _selectedFilter == type;
    
    return FilterChip(
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = selected ? type : null;
        });
      },
      avatar: Icon(icon, size: 18),
      label: Text(label),
      selectedColor: AppColors.bleuClair,
      checkmarkColor: AppColors.bleu,
    );
  }
}
