import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/services/health_service.dart';
import 'core/services/token_storage_service.dart';
import 'core/widgets/app_loading.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/home_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/services/auth_service.dart';
import 'features/edificios/providers/edificio_provider.dart';
import 'features/edificios/services/edificio_service.dart';
import 'features/users/providers/user_provider.dart';
import 'features/users/services/user_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UsersManagementApp());
}

class UsersManagementApp extends StatefulWidget {
  const UsersManagementApp({
    super.key,
    this.tokenStorage,
    this.apiClient,
  });

  final TokenStorageService? tokenStorage;
  final ApiClient? apiClient;

  @override
  State<UsersManagementApp> createState() => _UsersManagementAppState();
}

class _UsersManagementAppState extends State<UsersManagementApp> {
  late final TokenStorageService _tokenStorage;
  late final ApiClient _apiClient;
  late final HealthService _healthService;
  late final AuthProvider _authProvider;
  late final UserProvider _userProvider;
  late final EdificioProvider _edificioProvider;

  @override
  void initState() {
    super.initState();
    _tokenStorage = widget.tokenStorage ?? TokenStorageService();
    _apiClient = widget.apiClient ?? ApiClient(tokenStorage: _tokenStorage);
    _healthService = HealthService(_apiClient);

    _authProvider = AuthProvider(
      authService: AuthService(_apiClient),
      tokenStorage: _tokenStorage,
    );
    _userProvider = UserProvider(UserService(_apiClient));
    _edificioProvider = EdificioProvider(EdificioService(_apiClient));

    _apiClient.onUnauthorized = () async {
      _userProvider.clear();
      _edificioProvider.clear();
      await _authProvider.handleUnauthorized();
    };

    _authProvider.checkSession();
  }

  @override
  void dispose() {
    _authProvider.dispose();
    _userProvider.dispose();
    _edificioProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<HealthService>.value(value: _healthService),
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<UserProvider>.value(value: _userProvider),
        ChangeNotifierProvider<EdificioProvider>.value(
          value: _edificioProvider,
        ),
      ],
      child: MaterialApp(
        title: 'Gestión de Edificios y Usuarios',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((p) => p.status);

    switch (status) {
      case AuthStatus.initializing:
        return const Scaffold(
          body: AppLoading(message: 'Verificando sesión...'),
        );
      case AuthStatus.authenticated:
        return const HomeScreen();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
    }
  }
}
