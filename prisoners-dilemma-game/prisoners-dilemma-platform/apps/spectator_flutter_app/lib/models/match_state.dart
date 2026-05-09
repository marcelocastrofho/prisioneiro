class MatchStateModel {
  final String id;
  final String code;
  final List<String> players;
  final Map<String, String> moves;
  final String status;
  final Map<String, dynamic>? result;

  MatchStateModel({
    required this.id,
    required this.code,
    required this.players,
    required this.moves,
    required this.status,
    required this.result,
  });

  factory MatchStateModel.fromJson(Map<String, dynamic> json) {
    return MatchStateModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      players: (json['players'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      moves: (json['moves'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, v.toString())),
      status: json['status']?.toString() ?? 'waiting',
      result: json['result'] as Map<String, dynamic>?,
    );
  }
}