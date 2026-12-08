import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/health_response.dart';
import '../network/api_exception.dart';
import '../services/health_service.dart';

class ApiHealthBadge extends StatefulWidget {
  const ApiHealthBadge({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  State<ApiHealthBadge> createState() => _ApiHealthBadgeState();
}

class _ApiHealthBadgeState extends State<ApiHealthBadge> {
  HealthResponse? _health;
  String? _error;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    if (_checking || !mounted) return;
    setState(() {
      _checking = true;
      _error = null;
    });

    try {
      final healthService = context.read<HealthService>();
      final response = await healthService.checkHealth();
      if (!mounted) return;
      setState(() {
        _health = response;
        _checking = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _health = null;
        _error = e.message;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _health = null;
        _error = 'Sin conexión con la API';
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUp = _health?.isUp ?? false;
    final Color statusColor;
    final String label;

    if (_checking) {
      statusColor = Colors.amber.shade700;
      label = 'Verificando API...';
    } else if (isUp) {
      statusColor = Colors.green.shade700;
      label = widget.compact
          ? 'API ${_health!.status}'
          : 'API ${_health!.status} · ${_health!.name} v${_health!.version}';
    } else {
      statusColor = Theme.of(context).colorScheme.error;
      label = widget.compact ? 'API Offline' : (_error ?? 'API sin conexión');
    }

    if (widget.compact) {
      return InkWell(
        onTap: _check,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: statusColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_checking)
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: statusColor,
                  ),
                )
              else
                Icon(
                  isUp ? Icons.check_circle : Icons.cloud_off,
                  size: 14,
                  color: statusColor,
                ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListTile(
      leading: _checking
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              isUp ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
              color: statusColor,
            ),
      title: const Text('Estado del servidor'),
      subtitle: Text(
        label,
        style: TextStyle(color: statusColor),
      ),
      trailing: IconButton(
        tooltip: 'Verificar conexión',
        onPressed: _checking ? null : _check,
        icon: const Icon(Icons.refresh),
      ),
      onTap: _check,
    );
  }
}
