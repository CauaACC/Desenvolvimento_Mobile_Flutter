// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'package:sabore/CartaoReceita.dart';
import 'package:sabore/FavoritosStore.dart';
import 'package:sabore/HomePage.dart';
import 'package:sabore/Receita.dart';
import 'package:sabore/Tema.dart';

class FavoritasReceitas extends StatelessWidget {
  final VoidCallback? aoIrParaExplorar;

  const FavoritasReceitas({super.key, this.aoIrParaExplorar});

  @override
  Widget build(BuildContext context) {
    final store = FavoritosStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final favoritos = store.itens;
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CabecalhoSabore(),
              const SizedBox(height: 16),
              Text(
                'Favoritos',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              const Text(
                'Receitas salvas nesta sessão.',
                style: TextStyle(color: Tema.textoSecundario),
              ),
              const SizedBox(height: 16),
              if (favoritos.isEmpty)
                _FavoritosVazios(aoExplorar: aoIrParaExplorar)
              else
                _ListaFavoritos(favoritos: favoritos),
            ],
          ),
        );
      },
    );
  }
}

class _ListaFavoritos extends StatelessWidget {
  final List<Receita> favoritos;

  const _ListaFavoritos({required this.favoritos});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: favoritos.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final receita = favoritos[index];
            return CartaoReceita(
              receita: receita,
              aoTocar: () => Navigator.of(context).pushNamed(
                '/detalhe',
                arguments: receita,
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        const Text(
          'Toque no coração para remover.',
          style: TextStyle(color: Tema.textoSecundario, fontSize: 13),
        ),
      ],
    );
  }
}

class _FavoritosVazios extends StatelessWidget {
  final VoidCallback? aoExplorar;

  const _FavoritosVazios({required this.aoExplorar});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Tema.verdeClaro,
            ),
            child: const Icon(Icons.favorite_border, color: Tema.verdeEscuro),
          ),
          const SizedBox(height: 16),
          const Text(
            'Nenhum favorito',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Tema.verdeEscuro,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Marque uma receita como favorita para encontrá-la aqui.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Tema.textoSecundario),
          ),
          const SizedBox(height: 20),
          if (aoExplorar != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: aoExplorar,
                child: const Text('Explorar receitas'),
              ),
            ),
        ],
      ),
    );
  }
}
