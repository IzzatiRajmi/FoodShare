class CampusLocation {
  final String name;
  final double lat;
  final double lng;

  const CampusLocation(this.name, this.lat, this.lng);

  // A place only has a usable pin if its coordinates were filled in.
  bool get hasCoordinates => lat != 0 || lng != 0;
}

// "Other" means the poster types the place by hand, so there is no pin.
const CampusLocation otherLocation = CampusLocation('Other', 0, 0);

// TODO: replace each 0, 0 with real coordinates (right-click the spot in
// Google Maps and copy the numbers), and rename the places to match campus.
const List<CampusLocation> campusLocations = [
  CampusLocation('Cafe KHAR', 3.722186, 101.52057),
  CampusLocation('Cafe KZ', 3.724001, 101.518221),
  CampusLocation('Cafe Masjid', 3.720767, 101.523492),
  CampusLocation('Cafe DKP',3.722363, 101.526836),
  CampusLocation('Pusat Pelajar', 3.724575, 101.531114),
];
