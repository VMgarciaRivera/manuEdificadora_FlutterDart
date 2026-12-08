import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../models/create_user_request.dart';
import '../models/update_user_request.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../models/user_status.dart';
import '../providers/user_provider.dart';

class UserFormScreen extends StatefulWidget {
  const UserFormScreen({
    super.key,
    this.initialUser,
  });

  final UserModel? initialUser;

  bool get isEditing => initialUser != null;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late UserRole _selectedRole;
  late UserStatus _selectedStatus;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final user = widget.initialUser;
    _idController = TextEditingController(text: user?.id ?? '');
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _passwordController = TextEditingController();
    _selectedRole = user?.role ?? UserRole.member;
    _selectedStatus = user?.status ?? UserStatus.active;
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final provider = context.read<UserProvider>();
    UserModel? result;

    if (widget.isEditing) {
      result = await provider.updateUser(
        widget.initialUser!.id,
        UpdateUserRequest(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          role: _selectedRole,
          status: _selectedStatus,
        ),
      );
    } else {
      result = await provider.createUser(
        CreateUserRequest(
          id: _idController.text.trim(),
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          role: _selectedRole,
        ),
      );
    }

    if (!mounted) return;

    if (result != null) {
      showAppSnackBar(
        context,
        widget.isEditing
            ? 'Usuario actualizado exitosamente.'
            : 'Usuario creado exitosamente.',
      );
      Navigator.of(context).pop(result);
    } else {
      showAppSnackBar(
        context,
        provider.errorMessage ?? 'No se pudo guardar el usuario.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        context.select<UserProvider, bool>((p) => p.isSubmitting);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar usuario' : 'Nuevo usuario'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _idController,
                  label: 'ID de usuario',
                  hintText: 'Ej. usr-001',
                  prefixIcon: Icons.badge_outlined,
                  enabled: !widget.isEditing && !isSubmitting,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'El ID es obligatorio.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _nameController,
                  label: 'Nombre',
                  prefixIcon: Icons.person_outline,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) {
                      return 'El nombre es obligatorio.';
                    }
                    if (text.length < 3) {
                      return 'El nombre debe tener al menos 3 caracteres.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  label: 'Correo electrónico',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) {
                      return 'El correo es obligatorio.';
                    }
                    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    if (!emailRegex.hasMatch(text)) {
                      return 'Ingresa un correo electrónico válido.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _passwordController,
                  label: widget.isEditing
                      ? 'Nueva contraseña (opcional)'
                      : 'Contraseña',
                  helperText: widget.isEditing
                      ? 'Déjala vacía para conservar la contraseña actual.'
                      : 'Mínimo 8 caracteres.',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                  validator: (value) {
                    final text = value ?? '';
                    if (!widget.isEditing && text.trim().isEmpty) {
                      return 'La contraseña es obligatoria.';
                    }
                    if (text.trim().isNotEmpty && text.trim().length < 8) {
                      return 'La contraseña debe tener al menos 8 caracteres.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<UserRole>(
                  initialValue: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Rol',
                    prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: UserRole.values
                      .map(
                        (role) => DropdownMenuItem(
                          value: role,
                          child: Text('${role.label} (${role.apiValue})'),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (role) {
                          if (role != null) {
                            setState(() => _selectedRole = role);
                          }
                        },
                ),
                if (widget.isEditing) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<UserStatus>(
                    initialValue: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Estado',
                      prefixIcon: Icon(Icons.verified_user_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: UserStatus.values
                        .map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Text('${status.label} (${status.apiValue})'),
                          ),
                        )
                        .toList(),
                    onChanged: isSubmitting
                        ? null
                        : (status) {
                            if (status != null) {
                              setState(() => _selectedStatus = status);
                            }
                          },
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isSubmitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.isEditing
                          ? 'Guardar cambios'
                          : 'Crear usuario'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
