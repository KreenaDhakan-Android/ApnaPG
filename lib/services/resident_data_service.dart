
class ResidentDataService {
  ResidentDataService._();

  // Resident details collected from BasicInfoScreen.
  static final Map<String, dynamic> residentDraft = {};

  // Completed resident records displayed in ResidentsScreen.
  static final List<Map<String, dynamic>> residents = [];

  static void saveBasicInfo({
    required String name,
    required String course,
    required String year,
    required String college,
  }) {
    residentDraft
      ..clear()
      ..addAll({
        'name': name,
        'course': course,
        'year': year,
        'college': college,
      });
  }

  static void completeResident({
    required String room,
    required String bed,
  }) {
    final resident = Map<String, dynamic>.from(residentDraft);

    resident['room'] = room;
    resident['bed'] = bed;

    residents.add(resident);
    residentDraft.clear();
  }
}
