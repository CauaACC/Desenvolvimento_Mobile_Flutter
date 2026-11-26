// ignore_for_file: file_names

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:sabore/Receita.dart';

class ApiException implements Exception {
  final String mensagem;
  const ApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com/recipes';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Receita>> listarReceitas({int limit = 50}) async {
    final uri = Uri.parse('$_baseUrl?limit=$limit');
    return _buscarLista(uri);
  }

  Future<List<Receita>> pesquisarReceitas(String termo) async {
    final termoNormalizado = termo.trim();
    if (termoNormalizado.isEmpty) {
      throw const ApiException('Digite um nome para pesquisar.');
    }
    final uri = Uri.parse('$_baseUrl/search').replace(
      queryParameters: {'q': termoNormalizado},
    );
    return _buscarLista(uri);
  }

  Future<List<Receita>> _buscarLista(Uri uri) async {
    final resposta = await _executarGet(uri);
    final corpo = _decodificarCorpo(resposta.body);
    if (corpo is! Map<String, dynamic>) {
      throw const ApiException(
        'Resposta da API em formato inesperado.',
      );
    }
    final lista = corpo['recipes'];
    if (lista is! List) {
      throw const ApiException(
        'Resposta da API não contém a lista de receitas.',
      );
    }
    final receitas = <Receita>[];
    for (final item in lista) {
      if (item is Map<String, dynamic>) {
        try {
          receitas.add(Receita.fromJson(item));
        } on FormatException {
          continue;
        }
      }
    }
    return receitas;
  }

  Future<http.Response> _executarGet(Uri uri) async {
    try {
      final resposta = await _client.get(uri).timeout(_timeout);
      if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
        return resposta;
      }
      throw ApiException(
        'O servidor respondeu com status ${resposta.statusCode}.',
      );
    } on SocketException {
      throw const ApiException(
        'Sem conexão com a internet. Verifique a rede e tente novamente.',
      );
    } on TimeoutException {
      throw const ApiException(
        'A requisição demorou demais. Tente novamente.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Falha ao conectar no servidor. Tente novamente.',
      );
    }
  }

  dynamic _decodificarCorpo(String corpo) {
    try {
      return jsonDecode(corpo);
    } on FormatException {
      throw const ApiException(
        'Não foi possível interpretar a resposta da API.',
      );
    }
  }
}
