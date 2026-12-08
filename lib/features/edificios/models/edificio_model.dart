class EdificioModel {
  const EdificioModel({
    required this.id,
    required this.nombre,
    required this.metrosCuadrados,
    required this.altura,
    required this.numPisos,
    required this.numApartamentos,
    required this.numOficinas,
    required this.nomParqueadero,
    required this.numPisinas,
    required this.pais,
    required this.departamento,
    required this.ciudad,
    required this.tieneAsensor,
    required this.valorAdministracion,
    required this.tienzonaSocial,
  });

  final String id;
  final String nombre;
  final double metrosCuadrados;
  final double altura;
  final int numPisos;
  final int numApartamentos;
  final int numOficinas;
  final String nomParqueadero;
  final int numPisinas;
  final String pais;
  final String departamento;
  final String ciudad;
  final bool tieneAsensor;
  final double valorAdministracion;
  final bool tienzonaSocial;

  factory EdificioModel.fromJson(Map<String, dynamic> json) {
    return EdificioModel(
      id: json['id']?.toString() ?? '',
      nombre: json['nombre'] as String? ?? '',
      metrosCuadrados: _toDouble(json['metrosCuadrados']),
      altura: _toDouble(json['altura']),
      numPisos: _toInt(json['numPisos']),
      numApartamentos: _toInt(json['numApartamentos']),
      numOficinas: _toInt(json['numOficinas']),
      nomParqueadero: json['nomParqueadero'] as String? ?? '',
      numPisinas: _toInt(json['numPisinas']),
      pais: json['pais'] as String? ?? '',
      departamento: json['departamento'] as String? ?? '',
      ciudad: json['ciudad'] as String? ?? '',
      tieneAsensor: json['tieneAsensor'] as bool? ?? false,
      valorAdministracion: _toDouble(json['valorAdministracion']),
      tienzonaSocial: json['tienzonaSocial'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'metrosCuadrados': metrosCuadrados,
      'altura': altura,
      'numPisos': numPisos,
      'numApartamentos': numApartamentos,
      'numOficinas': numOficinas,
      'nomParqueadero': nomParqueadero,
      'numPisinas': numPisinas,
      'pais': pais,
      'departamento': departamento,
      'ciudad': ciudad,
      'tieneAsensor': tieneAsensor,
      'valorAdministracion': valorAdministracion,
      'tienzonaSocial': tienzonaSocial,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
