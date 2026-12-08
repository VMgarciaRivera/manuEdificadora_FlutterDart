class CreateEdificioRequest {
  const CreateEdificioRequest({
    this.id,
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

  final String? id;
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

  Map<String, dynamic> toJson() {
    final trimmedId = id?.trim();
    return {
      if (trimmedId != null && trimmedId.isNotEmpty) 'id': trimmedId,
      'nombre': nombre.trim(),
      'metrosCuadrados': metrosCuadrados,
      'altura': altura,
      'numPisos': numPisos,
      'numApartamentos': numApartamentos,
      'numOficinas': numOficinas,
      'nomParqueadero': nomParqueadero.trim(),
      'numPisinas': numPisinas,
      'pais': pais.trim(),
      'departamento': departamento.trim(),
      'ciudad': ciudad.trim(),
      'tieneAsensor': tieneAsensor,
      'valorAdministracion': valorAdministracion,
      'tienzonaSocial': tienzonaSocial,
    };
  }
}

class UpdateEdificioRequest {
  const UpdateEdificioRequest({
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

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre.trim(),
      'metrosCuadrados': metrosCuadrados,
      'altura': altura,
      'numPisos': numPisos,
      'numApartamentos': numApartamentos,
      'numOficinas': numOficinas,
      'nomParqueadero': nomParqueadero.trim(),
      'numPisinas': numPisinas,
      'pais': pais.trim(),
      'departamento': departamento.trim(),
      'ciudad': ciudad.trim(),
      'tieneAsensor': tieneAsensor,
      'valorAdministracion': valorAdministracion,
      'tienzonaSocial': tienzonaSocial,
    };
  }
}
