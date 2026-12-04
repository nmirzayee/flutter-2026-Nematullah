import 'package:users_api/features/users/geo.dart';

void main() {
  // Deliberately violate JSONPlaceholder's contract: lat must be a String.
  Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'});
}
