import 'dart:math' as math;

/// Utilitaire de calcul et manipulation de geohash
///
/// Le geohash est un encodage hiérarchique de coordonnées géographiques
/// qui permet des requêtes spatiales efficaces sur des bases de données
/// comme des bases de données spatiales.
///
/// Plus le préfixe est long, plus la zone est petite :
/// - 1 caractère ~ 5 000 km
/// - 2 caractères ~ 1 250 km
/// - 3 caractères ~ 156 km
/// - 4 caractères ~ 39 km
/// - 5 caractères ~ 4,9 km  (utilisé pour SOS 50m-100m)
/// - 6 caractères ~ 1,2 km
/// - 7 caractères ~ 152 m
/// - 8 caractères ~ 38 m
class Geohash {
  Geohash._();

  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  /// Calcule le geohash d'une position latitude/longitude
  ///
  /// [latitude] en degrés (ex: 3.8667 pour Yaoundé)
  /// [longitude] en degrés (ex: 11.5167 pour Yaoundé)
  /// [precision] nombre de caractères du geohash (défaut: 8)
  static String encode(double latitude, double longitude, {int precision = 8}) {
    if (precision < 1 || precision > 12) {
      throw ArgumentError('La précision doit être entre 1 et 12');
    }

    final List<int> bits = [];
    for (int i = 0; i < precision * 5; i++) {
      bits.add(0);
    }

    double latMin = -90.0, latMax = 90.0;
    double lonMin = -180.0, lonMax = 180.0;

    for (int i = 0; i < precision * 5; i++) {
      if (i % 2 == 0) {
        // Itération paire = longitude
        final double lonMid = (lonMin + lonMax) / 2;
        if (longitude >= lonMid) {
          bits[i] = 1;
          lonMin = lonMid;
        } else {
          lonMax = lonMid;
        }
      } else {
        // Itération impaire = latitude
        final double latMid = (latMin + latMax) / 2;
        if (latitude >= latMid) {
          bits[i] = 1;
          latMin = latMid;
        } else {
          latMax = latMid;
        }
      }
    }

    final StringBuffer hash = StringBuffer();
    for (int i = 0; i < precision; i++) {
      int value = 0;
      for (int j = 0; j < 5; j++) {
        if (i * 5 + j < bits.length) {
          value = (value << 1) | bits[i * 5 + j];
        }
      }
      hash.write(_base32[value]);
    }

    return hash.toString();
  }

  /// Calcule un préfixe geohash pour un rayon donné
  ///
  /// Retourne un préfixe de longueur appropriée pour filtrer les résultats
  /// dans un rayon autour de la position donnée.
  ///
  /// [rayonMetres] : rayon en mètres (50 ou 100 pour SOS)
  static String getPrefixForRadius(double latitude, double longitude, int rayonMetres) {
    int precision;
    if (rayonMetres <= 50) {
      precision = 8; // ~38m
    } else if (rayonMetres <= 200) {
      precision = 7; // ~152m
    } else if (rayonMetres <= 1000) {
      precision = 6; // ~1.2km
    } else if (rayonMetres <= 5000) {
      precision = 5; // ~4.9km
    } else {
      precision = 4; // ~39km
    }

    return encode(latitude, longitude, precision: precision);
  }

  /// Calcule les 8 cellules voisines d'un geohash (pour requêtes étendues)
  ///
  /// Utile pour trouver des utilisateurs dans une zone plus large
  /// autour d'une position donnée.
  static List<String> getNeighbors(String geohash) {
    final neighbors = <String>[];
    final (lat, lon) = decode(geohash);

    for (int dlat = -1; dlat <= 1; dlat++) {
      for (int dlon = -1; dlon <= 1; dlon++) {
        if (dlat == 0 && dlon == 0) continue;
        final nlat = lat + (dlat * 0.0001 * (9 - geohash.length));
        final nlon = lon + (dlon * 0.0001 * (9 - geohash.length));
        neighbors.add(encode(nlat, nlon, precision: geohash.length));
      }
    }

    return neighbors;
  }

  /// Décode un geohash en coordonnées (latitude, longitude)
  static (double, double) decode(String geohash) {
    if (geohash.isEmpty) return (0.0, 0.0);

    double latMin = -90.0, latMax = 90.0;
    double lonMin = -180.0, lonMax = 180.0;

    bool isEven = true;

    for (int i = 0; i < geohash.length; i++) {
      final char = geohash[i];
      final value = _base32.indexOf(char);
      if (value == -1) continue;

      for (int j = 4; j >= 0; j--) {
        final bit = (value >> j) & 1;
        if (isEven) {
          final lonMid = (lonMin + lonMax) / 2;
          if (bit == 1) {
            lonMin = lonMid;
          } else {
            lonMax = lonMid;
          }
        } else {
          final latMid = (latMin + latMax) / 2;
          if (bit == 1) {
            latMin = latMid;
          } else {
            latMax = latMid;
          }
        }
        isEven = !isEven;
      }
    }

    return ((latMin + latMax) / 2, (lonMin + lonMax) / 2);
  }

  /// Calcule la distance en mètres entre deux coordonnées (formule Haversine)
  static double distanceMetres(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    const double r = 6371000; // Rayon de la Terre en mètres
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final sinDLat = math.sin(dLat / 2);
    final sinDLon = math.sin(dLon / 2);
    final a = sinDLat * sinDLat +
        math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) * sinDLon * sinDLon;
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;
}
