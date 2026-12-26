class CreateGroupParams {
  String name;
  String description;
  List<String> members;
  String logo;
  CreateGroupParams({
    required this.name,
    required this.description,
    required this.members,
    required this.logo,
  });
}
