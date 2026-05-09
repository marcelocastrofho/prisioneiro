import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match_state.dart';

class ApiService {
  final String baseUrl;
  ApiService(this.baseUrl);

  Future<MatchStateModel> getMatchState(String code) async {
    final res = await http.get(Uri.parse('$baseUrl/matches/$code/state'));
    if (res.statusCode != 200) {
      throw Exception('Partida não encontrada (${res.statusCode})');
    }
    return MatchStateModel.fromJson(jsonDecode(res.body));
  }
}