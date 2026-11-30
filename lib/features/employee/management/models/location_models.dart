class CountryModel {
  final int id;
  final String name;
  final String code;

  CountryModel({
    required this.id,
    required this.name,
    required this.code,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) {
    return CountryModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
      };
}

class StateModel {
  final int id;
  final int countryId;
  final String name;
  final String? localName;
  final String? lgdCode;

  StateModel({
    required this.id,
    required this.countryId,
    required this.name,
    this.localName,
    this.lgdCode,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      countryId: int.tryParse(json['country_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      localName: json['local_name']?.toString(),
      lgdCode: json['lgd_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'country_id': countryId,
        'name': name,
        'local_name': localName,
        'lgd_code': lgdCode,
      };
}

class CityModel {
  final int id;
  final int stateId;
  final String name;
  final String? districtName;
  final String? lgdCode;

  CityModel({
    required this.id,
    required this.stateId,
    required this.name,
    this.districtName,
    this.lgdCode,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      stateId: int.tryParse(json['state_id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      districtName: json['district_name']?.toString(),
      lgdCode: json['lgd_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'state_id': stateId,
        'name': name,
        'district_name': districtName,
        'lgd_code': lgdCode,
      };
}
