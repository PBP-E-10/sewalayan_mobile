import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class ItemLocationMap extends StatelessWidget {
  const ItemLocationMap({super.key, required this.location});

  final LatLng location;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 200,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: location,
            initialZoom: 14,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.sewalayan_mobile',
              panBuffer: 0,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: location,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on,
                    size: 36,
                    color: Theme.of(context).colorScheme.primary,
                    semanticLabel: 'Lokasi barang',
                  ),
                ),
              ],
            ),
            const SimpleAttributionWidget(
              source: Text('© OpenStreetMap contributors'),
            ),
          ],
        ),
      ),
    );
  }
}
