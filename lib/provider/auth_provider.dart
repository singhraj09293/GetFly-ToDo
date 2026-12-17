import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final authProvider = FutureProvider<bool>((ref) async {
  final pref = await SharedPreferences.getInstance();
  final tokens = pref.getString('token');
  if (tokens == null) return false;
  return true;
});
