import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/health_provider.dart';

class HealthStorageStatus extends StatelessWidget {
  const HealthStorageStatus({super.key});

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    final hasError = health.errorMessage != null;

    return Row(
      children: [
        Icon(
          hasError ? Icons.error_outline : Icons.storage,
          color: hasError ? Colors.red : Colors.teal,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(health.storageStatus)),
      ],
    );
  }
}
