import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_delete_dialog.dart';
import '../models/edificio_model.dart';
import '../providers/edificio_provider.dart';
import '../widgets/edificio_card.dart';
import 'edificio_detail_screen.dart';
import 'edificio_form_screen.dart';

class EdificiosListScreen extends StatefulWidget {
  const EdificiosListScreen({super.key});

  @override
  State<EdificiosListScreen> createState() => _EdificiosListScreenState();
}

class _EdificiosListScreenState extends State<EdificiosListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EdificioProvider>().fetchEdificios();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    return context.read<EdificioProvider>().fetchEdificios();
  }

  Future<void> _openCreate() async {
    await Navigator.of(context).push<EdificioModel>(
      MaterialPageRoute(builder: (_) => const EdificioFormScreen()),
    );
  }

  Future<void> _openEdit(EdificioModel edificio) async {
    await Navigator.of(context).push<EdificioModel>(
      MaterialPageRoute(
        builder: (_) => EdificioFormScreen(initialEdificio: edificio),
      ),
    );
  }

  Future<void> _openDetail(EdificioModel edificio) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EdificioDetailScreen(
          edificioId: edificio.id,
          initialEdificio: edificio,
        ),
      ),
    );
  }

  Future<void> _deleteEdificio(EdificioModel edificio) async {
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
      showAppSnackBar(context, 'Edificio "${edificio.nombre}" eliminado.');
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
    final provider = context.watch<EdificioProvider>();

    final filtered = provider.edificios.where((e) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return e.nombre.toLowerCase().contains(q) ||
          e.ciudad.toLowerCase().contains(q) ||
          e.departamento.toLowerCase().contains(q) ||
          e.pais.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, ciudad, departamento o país...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Expanded(child: _buildList(provider, filtered)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add_business),
        label: const Text('Nuevo edificio'),
      ),
    );
  }

  Widget _buildList(
    EdificioProvider provider,
    List<EdificioModel> edificios,
  ) {
    if (provider.isLoading && provider.edificios.isEmpty) {
      return const AppLoading(message: 'Cargando edificios...');
    }

    if (provider.errorMessage != null && provider.edificios.isEmpty) {
      return AppErrorView(
        message: provider.errorMessage!,
        onRetry: _refresh,
      );
    }

    if (edificios.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.apartment_outlined,
                      size: 56,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _query.isEmpty
                          ? 'No hay edificios registrados.'
                          : 'No se encontraron edificios para "$_query".',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 88, top: 4),
        itemCount: edificios.length,
        itemBuilder: (context, index) {
          final edificio = edificios[index];
          return EdificioCard(
            edificio: edificio,
            onTap: () => _openDetail(edificio),
            onEdit: () => _openEdit(edificio),
            onDelete: () => _deleteEdificio(edificio),
          );
        },
      ),
    );
  }
}
