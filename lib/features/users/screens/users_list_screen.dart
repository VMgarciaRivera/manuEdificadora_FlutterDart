import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_delete_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../widgets/user_card.dart';
import 'user_detail_screen.dart';
import 'user_form_screen.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<UserProvider>().fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    return context.read<UserProvider>().fetchUsers();
  }

  Future<void> _openCreate() async {
    await Navigator.of(context).push<UserModel>(
      MaterialPageRoute(builder: (_) => const UserFormScreen()),
    );
  }

  Future<void> _openEdit(UserModel user) async {
    await Navigator.of(context).push<UserModel>(
      MaterialPageRoute(builder: (_) => UserFormScreen(initialUser: user)),
    );
  }

  Future<void> _openDetail(UserModel user) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UserDetailScreen(
          userId: user.id,
          initialUser: user,
        ),
      ),
    );
  }

  Future<void> _deleteUser(UserModel user) async {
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
      showAppSnackBar(context, 'Usuario "${user.name}" eliminado.');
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
    final auth = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();

    if (!auth.canViewUsers) {
      return const AppErrorView(
        icon: Icons.lock_outline,
        message: 'No tienes permisos para consultar la lista de usuarios.',
      );
    }

    final filteredUsers = userProvider.users.where((user) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return user.name.toLowerCase().contains(q) ||
          user.email.toLowerCase().contains(q) ||
          user.id.toLowerCase().contains(q) ||
          user.role.apiValue.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, correo, ID o rol...',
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
          Expanded(
            child: _buildList(userProvider, filteredUsers, auth.canManageUsers),
          ),
        ],
      ),
      floatingActionButton: auth.canManageUsers
          ? FloatingActionButton.extended(
              onPressed: _openCreate,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Nuevo usuario'),
            )
          : null,
    );
  }

  Widget _buildList(
    UserProvider provider,
    List<UserModel> users,
    bool canManage,
  ) {
    if (provider.isLoading && provider.users.isEmpty) {
      return const AppLoading(message: 'Cargando usuarios...');
    }

    if (provider.errorMessage != null && provider.users.isEmpty) {
      return AppErrorView(
        message: provider.errorMessage!,
        onRetry: _refresh,
      );
    }

    if (users.isEmpty) {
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
                      Icons.people_outline,
                      size: 56,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _query.isEmpty
                          ? 'No hay usuarios registrados.'
                          : 'No se encontraron usuarios para "$_query".',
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
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return UserCard(
            user: user,
            canManage: canManage,
            onTap: () => _openDetail(user),
            onEdit: canManage ? () => _openEdit(user) : null,
            onDelete: canManage ? () => _deleteUser(user) : null,
          );
        },
      ),
    );
  }
}
