import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../models/edificio_model.dart';
import '../models/edificio_request.dart';
import '../providers/edificio_provider.dart';

class EdificioFormScreen extends StatefulWidget {
  const EdificioFormScreen({
    super.key,
    this.initialEdificio,
  });

  final EdificioModel? initialEdificio;

  bool get isEditing => initialEdificio != null;

  @override
  State<EdificioFormScreen> createState() => _EdificioFormScreenState();
}

class _EdificioFormScreenState extends State<EdificioFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreController;
  late final TextEditingController _metrosCuadradosController;
  late final TextEditingController _alturaController;
  late final TextEditingController _numPisosController;
  late final TextEditingController _numApartamentosController;
  late final TextEditingController _numOficinasController;
  late final TextEditingController _nomParqueaderoController;
  late final TextEditingController _numPisinasController;
  late final TextEditingController _paisController;
  late final TextEditingController _departamentoController;
  late final TextEditingController _ciudadController;
  late final TextEditingController _valorAdministracionController;

  late bool _tieneAsensor;
  late bool _tienzonaSocial;

  @override
  void initState() {
    super.initState();
    final e = widget.initialEdificio;
    _nombreController = TextEditingController(text: e?.nombre ?? '');
    _metrosCuadradosController = TextEditingController(
      text: e != null ? e.metrosCuadrados.toString() : '',
    );
    _alturaController = TextEditingController(
      text: e != null ? e.altura.toString() : '',
    );
    _numPisosController = TextEditingController(
      text: e != null ? e.numPisos.toString() : '',
    );
    _numApartamentosController = TextEditingController(
      text: e != null ? e.numApartamentos.toString() : '0',
    );
    _numOficinasController = TextEditingController(
      text: e != null ? e.numOficinas.toString() : '0',
    );
    _nomParqueaderoController =
        TextEditingController(text: e?.nomParqueadero ?? '');
    _numPisinasController = TextEditingController(
      text: e != null ? e.numPisinas.toString() : '0',
    );
    _paisController = TextEditingController(text: e?.pais ?? '');
    _departamentoController =
        TextEditingController(text: e?.departamento ?? '');
    _ciudadController = TextEditingController(text: e?.ciudad ?? '');
    _valorAdministracionController = TextEditingController(
      text: e != null ? e.valorAdministracion.toString() : '0',
    );
    _tieneAsensor = e?.tieneAsensor ?? false;
    _tienzonaSocial = e?.tienzonaSocial ?? false;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _metrosCuadradosController.dispose();
    _alturaController.dispose();
    _numPisosController.dispose();
    _numApartamentosController.dispose();
    _numOficinasController.dispose();
    _nomParqueaderoController.dispose();
    _numPisinasController.dispose();
    _paisController.dispose();
    _departamentoController.dispose();
    _ciudadController.dispose();
    _valorAdministracionController.dispose();
    super.dispose();
  }

  String? _requiredText(String? value, String label) {
    if ((value ?? '').trim().isEmpty) {
      return '$label es obligatorio.';
    }
    return null;
  }

  String? _positiveDouble(String? value, String label) {
    final text = (value ?? '').trim().replaceAll(',', '.');
    if (text.isEmpty) return '$label es obligatorio.';
    final parsed = double.tryParse(text);
    if (parsed == null || parsed <= 0) {
      return '$label debe ser mayor a cero.';
    }
    return null;
  }

  String? _nonNegativeDouble(String? value, String label) {
    final text = (value ?? '').trim().replaceAll(',', '.');
    if (text.isEmpty) return '$label es obligatorio.';
    final parsed = double.tryParse(text);
    if (parsed == null || parsed < 0) {
      return '$label no puede ser negativo.';
    }
    return null;
  }

  String? _positiveInt(String? value, String label) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return '$label es obligatorio.';
    final parsed = int.tryParse(text);
    if (parsed == null || parsed <= 0) {
      return '$label debe ser un entero mayor a cero.';
    }
    return null;
  }

  String? _nonNegativeInt(String? value, String label) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return '$label es obligatorio.';
    final parsed = int.tryParse(text);
    if (parsed == null || parsed < 0) {
      return '$label debe ser un entero mayor o igual a cero.';
    }
    return null;
  }

  double _parseDouble(TextEditingController c) {
    return double.parse(c.text.trim().replaceAll(',', '.'));
  }

  int _parseInt(TextEditingController c) {
    return int.parse(c.text.trim());
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final provider = context.read<EdificioProvider>();
    EdificioModel? result;

    if (widget.isEditing) {
      result = await provider.updateEdificio(
        widget.initialEdificio!.id,
        UpdateEdificioRequest(
          nombre: _nombreController.text.trim(),
          metrosCuadrados: _parseDouble(_metrosCuadradosController),
          altura: _parseDouble(_alturaController),
          numPisos: _parseInt(_numPisosController),
          numApartamentos: _parseInt(_numApartamentosController),
          numOficinas: _parseInt(_numOficinasController),
          nomParqueadero: _nomParqueaderoController.text.trim(),
          numPisinas: _parseInt(_numPisinasController),
          pais: _paisController.text.trim(),
          departamento: _departamentoController.text.trim(),
          ciudad: _ciudadController.text.trim(),
          tieneAsensor: _tieneAsensor,
          valorAdministracion: _parseDouble(_valorAdministracionController),
          tienzonaSocial: _tienzonaSocial,
        ),
      );
    } else {
      result = await provider.createEdificio(
        CreateEdificioRequest(
          nombre: _nombreController.text.trim(),
          metrosCuadrados: _parseDouble(_metrosCuadradosController),
          altura: _parseDouble(_alturaController),
          numPisos: _parseInt(_numPisosController),
          numApartamentos: _parseInt(_numApartamentosController),
          numOficinas: _parseInt(_numOficinasController),
          nomParqueadero: _nomParqueaderoController.text.trim(),
          numPisinas: _parseInt(_numPisinasController),
          pais: _paisController.text.trim(),
          departamento: _departamentoController.text.trim(),
          ciudad: _ciudadController.text.trim(),
          tieneAsensor: _tieneAsensor,
          valorAdministracion: _parseDouble(_valorAdministracionController),
          tienzonaSocial: _tienzonaSocial,
        ),
      );
    }

    if (!mounted) return;

    if (result != null) {
      showAppSnackBar(
        context,
        widget.isEditing
            ? 'Edificio actualizado exitosamente.'
            : 'Edificio creado exitosamente.',
      );
      Navigator.of(context).pop(result);
    } else {
      showAppSnackBar(
        context,
        provider.errorMessage ?? 'No se pudo guardar el edificio.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        context.select<EdificioProvider, bool>((p) => p.isSubmitting);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar edificio' : 'Nuevo edificio'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionHeader(title: 'Información general'),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _nombreController,
                  label: 'Nombre del edificio',
                  prefixIcon: Icons.apartment_outlined,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _requiredText(v, 'El nombre'),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _nomParqueaderoController,
                  label: 'Nombre del parqueadero',
                  prefixIcon: Icons.local_parking_outlined,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      _requiredText(v, 'El nombre del parqueadero'),
                ),
                const SizedBox(height: 20),
                _SectionHeader(title: 'Ubicación'),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _paisController,
                  label: 'País',
                  prefixIcon: Icons.public_outlined,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _requiredText(v, 'El país'),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _departamentoController,
                  label: 'Departamento',
                  prefixIcon: Icons.map_outlined,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _requiredText(v, 'El departamento'),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _ciudadController,
                  label: 'Ciudad',
                  prefixIcon: Icons.location_city_outlined,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  validator: (v) => _requiredText(v, 'La ciudad'),
                ),
                const SizedBox(height: 20),
                _SectionHeader(title: 'Dimensiones y distribución'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _metrosCuadradosController,
                        label: 'Metros² (> 0)',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        enabled: !isSubmitting,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            _positiveDouble(v, 'Metros cuadrados'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _alturaController,
                        label: 'Altura m (> 0)',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        enabled: !isSubmitting,
                        textInputAction: TextInputAction.next,
                        validator: (v) => _positiveDouble(v, 'La altura'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _numPisosController,
                        label: 'Pisos (> 0)',
                        keyboardType: TextInputType.number,
                        enabled: !isSubmitting,
                        textInputAction: TextInputAction.next,
                        validator: (v) => _positiveInt(v, 'Número de pisos'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _numApartamentosController,
                        label: 'Apartamentos',
                        keyboardType: TextInputType.number,
                        enabled: !isSubmitting,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            _nonNegativeInt(v, 'Número de apartamentos'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _numOficinasController,
                        label: 'Oficinas',
                        keyboardType: TextInputType.number,
                        enabled: !isSubmitting,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            _nonNegativeInt(v, 'Número de oficinas'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _numPisinasController,
                        label: 'Piscinas',
                        keyboardType: TextInputType.number,
                        enabled: !isSubmitting,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            _nonNegativeInt(v, 'Número de piscinas'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionHeader(title: 'Administración y comodidades'),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _valorAdministracionController,
                  label: 'Valor de administración',
                  prefixIcon: Icons.attach_money,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      _nonNegativeDouble(v, 'El valor de administración'),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('¿Tiene ascensor?'),
                  secondary: const Icon(Icons.elevator_outlined),
                  value: _tieneAsensor,
                  onChanged: isSubmitting
                      ? null
                      : (val) => setState(() => _tieneAsensor = val),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('¿Tiene zona social?'),
                  secondary: const Icon(Icons.deck_outlined),
                  value: _tienzonaSocial,
                  onChanged: isSubmitting
                      ? null
                      : (val) => setState(() => _tienzonaSocial = val),
                ),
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
                          : 'Crear edificio'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
    );
  }
}
