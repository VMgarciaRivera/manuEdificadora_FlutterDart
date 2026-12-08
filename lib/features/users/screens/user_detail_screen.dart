import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_delete_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/widgets/role_badge.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import 'user_form_screen.dart';

class UserDetailScreen extends StatefulWidget {
  const UserDetailScreen({
    super.key,
    required this.userId,
    this.initialUser,
  });

  final String userId;
  final UserModel? initialUser;

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  UserModel? _user;
  String? _error;

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDetail());
  }

  Future<void> _loadDetail() async {
    final provider = context.read<UserProvider>();
    final fetched = await provider.fetchUserById(widget.userId);
    if (!mounted) return;
    setState(() {
      if (fetched != null) {
        _user = fetched;
        _error = null;
      } else if (_user == null) {
        _error = provider.errorMessage ?? 'No se pudo cargar el usuario.';
      }
    });
  }

  Future<void> _editUser() async {
    final user = _user;
    if (user == null) return;
    final updated = await Navigator.of(context).push<UserModel>(
      MaterialPageRoute(
        builder: (_) => UserFormScreen(initialUser: user),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _user = updated);
    }
  }

  Future<void> _deleteUser() async {
    final user = _user;
    if (user == null) return;

    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Eliminar usuario',
      content: '¿Seguro que deseas eliminar permanentemente a "${user.name}"?',
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<UserProvider>();
    final deleted = await provider.deleteUser(user.id);
    if (!mounted) return;

    if (deleted) {
      showAppSnackBar(context, 'Usuario eliminado exitosamente.');
      Navigator.of(context).pop(true);
    } else {
      showAppSnackBar(
        context,
        provider.errorMessage ?? 'No se pudo eliminar el usuario.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canManage = context.select<AuthProvider, bool>(
      (auth) => auth.canManageUsers,
    );
    final isLoading = context.select<UserProvider, bool>(
      (p) => p.isLoadingDetail,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de usuario'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            onPressed: isLoading ? null : _loadDetail,
            icon: const Icon(Icons.refresh),
          ),
          if (canManage && _user != null) ...[
            IconButton(
              tooltip: 'Editar',
              onPressed: _editUser,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Eliminar',
              onPressed: _deleteUser,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: _buildBody(isLoading),
    );
  }

  Widget _buildBody(bool isLoading) {
    if (isLoading && _user == null) {
      return const AppLoading(message: 'Cargando usuario...');
    }

    if (_error != null && _user == null) {
      return AppErrorView(
        message: _error!,
        onRetry: _loadDetail,
      );
    }

    final user = _user!;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: _loadDetail,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.person,
                      size: 36,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  RoleBadge(role: user.role),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('ID'),
                  subtitle: Text(user.id),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Correo electrónico'),
                  subtitle: Text(user.email),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: const Text('Rol'),
                  subtitle: Text('${user.role.label} (${user.role.apiValue})'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Estado'),
                  subtitle:
                      Text('${user.status.label} (${user.status.apiValue})'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
