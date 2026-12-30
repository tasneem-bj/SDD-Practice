import 'package:flutter/material.dart';

import '../api/health_api.dart';
import '../l10n/app_localizations.dart';

/// Temporary start screen: checks that the app can reach the Laravel API.
/// Later phases replace it with the real start flow.
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key, required this.api});

  final HealthApi api;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  /// Null while the check runs.
  HealthStatus? _status;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() => _status = null);
    final status = await widget.api.check();
    if (mounted) {
      setState(() => _status = status);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).healthTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _content(context),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final retry = FilledButton(onPressed: _check, child: Text(texts.retry));

    switch (_status) {
      case null:
        return [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(texts.healthChecking, style: textTheme.titleMedium),
        ];
      case HealthStatus.connected:
        return [
          const Icon(Icons.check_circle, size: 48, color: Colors.green),
          const SizedBox(height: 16),
          Text(texts.healthConnected, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(texts.healthDatabaseOk),
        ];
      case HealthStatus.databaseUnavailable:
        return [
          const Icon(Icons.warning_amber, size: 48, color: Colors.orange),
          const SizedBox(height: 16),
          Text(
            texts.healthDatabaseUnavailable,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          retry,
        ];
      case HealthStatus.unreachable:
        return [
          const Icon(Icons.cloud_off, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(texts.healthUnreachable, style: textTheme.titleMedium),
          const SizedBox(height: 16),
          retry,
        ];
    }
  }
}
