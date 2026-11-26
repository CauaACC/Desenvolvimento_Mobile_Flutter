// ignore_for_file: file_names

class Receita {
  final int id;
  final String nome;
  final List<String> ingredientes;
  final List<String> instrucoes;
  final int? tempoPreparoMin;
  final int? tempoCozimentoMin;
  final int? porcoes;
  final String? dificuldade;
  final String? cozinha;
  final num? avaliacao;
  final String? imagemUrl;
  final List<String> tiposRefeicao;

  const Receita({
    required this.id,
    required this.nome,
    required this.ingredientes,
    required this.instrucoes,
    this.tempoPreparoMin,
    this.tempoCozimentoMin,
    this.porcoes,
    this.dificuldade,
    this.cozinha,
    this.avaliacao,
    this.imagemUrl,
    this.tiposRefeicao = const [],
  });

  int? get tempoTotalMin {
    if (tempoPreparoMin == null && tempoCozimentoMin == null) return null;
    return (tempoPreparoMin ?? 0) + (tempoCozimentoMin ?? 0);
  }

  static Receita fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId is! int) {
      throw const FormatException('Campo "id" ausente ou inválido.');
    }
    final rawName = json['name'];
    if (rawName is! String) {
      throw const FormatException('Campo "name" ausente ou inválido.');
    }

    return Receita(
      id: rawId,
      nome: rawName,
      ingredientes: _parseStringList(json['ingredients']),
      instrucoes: _parseStringList(json['instructions']),
      tempoPreparoMin: _parseIntOrNull(json['prepTimeMinutes']),
      tempoCozimentoMin: _parseIntOrNull(json['cookTimeMinutes']),
      porcoes: _parseIntOrNull(json['servings']),
      dificuldade: json['difficulty'] is String
          ? json['difficulty'] as String
          : null,
      cozinha: json['cuisine'] is String ? json['cuisine'] as String : null,
      avaliacao: json['rating'] is num ? json['rating'] as num : null,
      imagemUrl: json['image'] is String ? json['image'] as String : null,
      tiposRefeicao: _parseStringList(json['mealType']),
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.whereType<String>().toList(growable: false);
    }
    return const [];
  }

  static int? _parseIntOrNull(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }
}
