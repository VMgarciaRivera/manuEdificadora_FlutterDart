import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/widgets/api_health_badge.dart';
import '../../edificios/providers/edificio_provider.dart';
import '../../edificios/screens/edificios_list_screen.dart';
import '../../users/providers/user_provider.dart';
import '../../users/screens/users_list_screen.dart';
import '../providers/auth_provider.dart';
import '../widgets/role_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  Future<void> _confirmAndLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Deseas cerrar tu sesión actual?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    context.read<UserProvider>().clear();
    context.read<EdificioProvider>().clear();
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final session = auth.session;
    final canViewUsers = auth.canViewUsers;

    final tabs = <_HomeTab>[
      const _HomeTab(
        title: 'Edificios',
        icon: Icons.apartment_outlined,
        selectedIcon: Icons.apartment,
        screen: EdificiosListScreen(),
      ),
      if (canViewUsers)
        const _HomeTab(
          title: 'Usuarios',
          icon: Icons.people_outline,
          selectedIcon: Icons.people,
          screen: UsersListScreen(),
        ),
    ];

    final safeIndex = _selectedIndex >= tabs.length ? 0 : _selectedIndex;
    final currentTab = tabs[safeIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTab.title),
        actions: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Center(child: ApiHealthBadge(compact: true)),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _confirmAndLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                currentAccountPicture: CircleAvatar(
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    size: 32,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                accountName: Row(
                  children: [
                    Flexible(
                      child: Text(
                        session?.userId ?? 'Usuario',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (session != null) ...[
                      const SizedBox(width: 8),
                      RoleBadge(role: session.role),
                    ],
                  ],
                ),
                accountEmail: Text(
                  session?.email.isNotEmpty == true
                      ? session!.email
                      : 'Sesión activa',
                ),
              ),
              for (var i = 0; i < tabs.length; i++)
                ListTile(
                  leading: Icon(
                    safeIndex == i ? tabs[i].selectedIcon : tabs[i].icon,
                  ),
                  title: Text(tabs[i].title),
                  selected: safeIndex == i,
                  onTap: () {
                    setState(() => _selectedIndex = i);
                    Navigator.of(context).pop();
                  },
                ),
              const Divider(),
              const ApiHealthBadge(),
              ListTile(
                leading: const Icon(Icons.dns_outlined),
                title: const Text('Endpoint API'),
                subtitle: Text(ApiConstants.baseUrl),
              ),
              const Spacer(),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _confirmAndLogout();
                },
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: safeIndex,
        children: tabs.map((t) => t.screen).toList(),
      ),
      bottomNavigationBar: tabs.length > 1
          ? NavigationBar(
              selectedIndex: safeIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: tabs
                  .map(
                    (tab) => NavigationDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.selectedIcon),
                      label: tab.title,
                    ),
                  )
                  .toList(),
            )
          : null,
    );
  }
}

class _HomeTab {
  const _HomeTab({
    required this.title,
    required this.icon,
    required this.selectedIcon,
    required this.screen,
  });

  final String title;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
}
