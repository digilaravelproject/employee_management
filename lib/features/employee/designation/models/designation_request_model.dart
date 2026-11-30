class DesignationRequestModel {
  final String name;
  final List<String> skills;

  DesignationRequestModel({
    required this.name,
    this.skills = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "skills": skills,
    };
  }
}
