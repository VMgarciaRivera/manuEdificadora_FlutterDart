import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_delete_dialog.dart';
import '../models/edificio_model.dart';
import '../providers/edificio_provider.dart';
import 'edificio_form_screen.dart';

class EdificioDetailScreen extends StatefulWidget {
  const EdificioDetailScreen({
    super.key,
    required this.edificioId,
    this.initialEdificio,
  });

  final String edificioId;
  final EdificioModel? initialEdificio;

  @override
  State<EdificioDetailScreen> createState() => _EdificioDetailScreenState();
}

class _EdificioDetailScreenState extends State<EdificioDetailScreen> {
  EdificioModel? _edificio;
  String? _error;

  @override
  void initState() {
    super.initState();
    _edificio = widget.initialEdificio;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDetail());
  }

  Future<void> _loadDetail() async {
    final provider = context.read<EdificioProvider>();
    final fetched = await provider.fetchEdificioById(widget.edificioId);
    if (!mounted) return;
    setState(() {
      if (fetched != null) {
        _edificio = fetched;
        _error = null;
      } else if (_edificio == null) {
        _error = provider.errorMessage ?? 'No se pudo cargar el edificio.';
      }
    });
  }

  Future<void> _editEdificio() async {
    final edificio = _edificio;
    if (edificio == null) return;
    final updated = await Navigator.of(context).push<EdificioModel>(
      MaterialPageRoute(
        builder: (_) => EdificioFormScreen(initialEdificio: edificio),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _edificio = updated);
    }
  }

  Future<void> _deleteEdificio() async {
    final edificio = _edificio;
    if (edificio == null) return;

    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Eliminar edificio',
      content: '¿Seguro que deseas eliminar "${edificio.nombre}"?',
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<EdificioProvider>();
    final deleted = await provider.deleteEdificio(edificio.id);
    if (!mounted) return;

    if (deleted) {
      showAppSnackBar(context, 'Edificio eliminado exitosamente.');
      Navigator.of(context).pop(true);
    } else {
      showAppSnackBar(
        context,
        provider.errorMessage ?? 'No se pudo eliminar el edificio.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<EdificioProvider, bool>(
      (p) => p.isLoadingDetail,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de edificio'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            onPressed: isLoading ? null : _loadDetail,
            icon: const Icon(Icons.refresh),
          ),
          if (_edificio != null) ...[
            IconButton(
              tooltip: 'Editar',
              onPressed: _editEdificio,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Eliminar',
              onPressed: _deleteEdificio,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: _buildBody(isLoading),
    );
  }

  Widget _buildBody(bool isLoading) {
    if (isLoading && _edificio == null) {
      return const AppLoading(message: 'Cargando edificio...');
    }

    if (_error != null && _edificio == null) {
      return AppErrorView(
        message: _error!,
        onRetry: _loadDetail,
      );
    }

    final e = _edificio!;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: _loadDetail,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Icon(
                      Icons.apartment_rounded,
                      size: 32,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    e.nombre,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${e.ciudad}, ${e.departamento} · ${e.pais}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.fingerprint,
                  label: 'ID (UUID)',
                  value: e.id,
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.square_foot,
                  label: 'Metros cuadrados',
                  value: '${e.metrosCuadrados} m²',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.height,
                  label: 'Altura',
                  value: '${e.altura} m',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.layers_outlined,
                  label: 'Número de pisos',
                  value: '${e.numPisos}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.home_outlined,
                  label: 'Apartamentos',
                  value: '${e.numApartamentos}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.business_center_outlined,
                  label: 'Oficinas',
                  value: '${e.numOficinas}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.local_parking_outlined,
                  label: 'Parqueadero',
                  value: e.nomParqueadero,
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.pool_outlined,
                  label: 'Piscinas',
                  value: '${e.numPisinas}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.attach_money,
                  label: 'Valor administración',
                  value: '\$${e.valorAdministracion.toStringAsFixed(2)}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.elevator_outlined,
                  label: 'Ascensor',
                  value: e.tieneAsensor ? 'Sí' : 'No',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.deck_outlined,
                  label: 'Zona social',
                  value: e.tienzonaSocial ? 'Sí' : 'No',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
