import 'package:shared_preferences/shared_preferences.dart';

class StorageService 
{
  static const String _tokenKey = 'jwt_token';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _totalMinutesKey = 'total_minutes';
  static const String _totalSessionsKey = 'total_sessions';
  static const String _streakKey = 'streak';
  static const String _lastMeditationDateKey = 'last_meditation_date';

  // --- Authentication ---

  static Future<void> saveToken(String token) async 
  {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async 
  {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveUserInfo(String name, String email) async 
  {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
    await prefs.setString(_userEmailKey, email);
  }

  static Future<bool> isLoggedIn() async 
  {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<String> getUserName() async 
  {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey) ?? 'Meditator';
  }

  static Future<void> logout() async 
  {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
  }

  // --- Progress Tracking ---

  static Future<int> getTotalMinutes() async 
  {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalMinutesKey) ?? 0;
  }

  static Future<int> getTotalSessions() async 
  {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalSessionsKey) ?? 0;
  }

  static Future<int> getStreak() async 
  {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  static Future<void> addMeditationSession(int minutes) async 
  {
    final prefs = await SharedPreferences.getInstance();

    // Update total minutes
    int totalMinutes = prefs.getInt(_totalMinutesKey) ?? 0;
    await prefs.setInt(_totalMinutesKey, totalMinutes + minutes);

    // Update total sessions
    int totalSessions = prefs.getInt(_totalSessionsKey) ?? 0;
    await prefs.setInt(_totalSessionsKey, totalSessions + 1);

    // Update streak
    await _updateStreak(prefs);
  }

  static Future<void> _updateStreak(SharedPreferences prefs) async 
  {
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month}-${today.day}';
    final lastDateStr = prefs.getString(_lastMeditationDateKey);

    if (lastDateStr == null) 
    {
      // First meditation ever
      await prefs.setInt(_streakKey, 1);
    } 

    else if (lastDateStr == todayStr) {
      // Already meditated today, streak unchanged
      return;
    } 

    else 
    {
      final lastDate = _parseDate(lastDateStr);
      final difference = today.difference(lastDate).inDays;

      if (difference == 1) 
      {
        // Consecutive day
        int streak = prefs.getInt(_streakKey) ?? 0;
        await prefs.setInt(_streakKey, streak + 1);
      } 

      else if (difference > 1) 
      {
        // Streak broken
        await prefs.setInt(_streakKey, 1);
      }
    }

    await prefs.setString(_lastMeditationDateKey, todayStr);
  }

  static DateTime _parseDate(String dateStr) 
  {
    final parts = dateStr.split('-');

    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static Future<Map<String, int>> getProgress() async 
  {
    return 
    {
      'totalMinutes': await getTotalMinutes(),
      'totalSessions': await getTotalSessions(),
      'streak': await getStreak(),
    };
  }
}
