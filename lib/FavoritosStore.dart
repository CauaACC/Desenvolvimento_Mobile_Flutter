// ignore_for_file: file_names

import 'package:flutter/foundation.dart';

import 'package:sabore/Receita.dart';

class FavoritosStore extends ChangeNotifier {
  FavoritosStore._();

  static final FavoritosStore instance = FavoritosStore._();

  final Map<int, Receita> _porId = <int, Receita>{};

  List<Receita> get itens => List.unmodifiable(_porId.values);

  int get total => _porId.length;

  bool contem(int id) => _porId.containsKey(id);

  void alternar(Receita receita) {
    if (_porId.containsKey(receita.id)) {
      _porId.remove(receita.id);
    } else {
      _porId[receita.id] = receita;
    }
    notifyListeners();
  }

  void remover(int id) {
    if (_porId.remove(id) != null) {
      notifyListeners();
    }
  }
}
