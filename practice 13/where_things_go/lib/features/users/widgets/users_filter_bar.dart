import 'package:flutter/material.dart';

class UsersFilterBar extends StatelessWidget {
  const UsersFilterBar({
    super.key,
    required this.city,
    required this.cities,
    required this.onCityChanged,
    required this.onRefresh,
    required this.loading,
  });

  final String? city;
  final List<String> cities;
  final ValueChanged<String?> onCityChanged;
  final VoidCallback onRefresh;
  final bool loading;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String?>(
                value: city,
                decoration: const InputDecoration(
                  labelText: 'Filter by city',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All cities'),
                  ),
                  ...cities.map(
                    (value) => DropdownMenuItem<String?>(
                      value: value,
                      child: Text(value),
                    ),
                  ),
                ],
                onChanged: onCityChanged,
              ),
            ),
            IconButton(
              tooltip: 'Refresh users',
              onPressed: loading ? null : onRefresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      );
}
