import '../models/preference.dart';

abstract class PreferenceRepository {
  Future<Preference> getPreference(String userId);
  Future<void> savePreference(String userId, Preference preference);
}
