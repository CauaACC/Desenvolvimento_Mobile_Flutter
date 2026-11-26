// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'package:sabore/FavoritosStore.dart';
import 'package:sabore/Receita.dart';
import 'package:sabore/Tema.dart';

class DetalheReceita extends StatelessWidget {
  const DetalheReceita({super.key});

  @override
  Widget build(BuildContext context) {
    final receita = ModalRoute.of(context)!.settings.arguments as Receita;
    final store = FavoritosStore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receita'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final favorito = store.contem(receita.id);
              return IconButton(
                tooltip:
                    favorito ? 'Remover dos favoritos' : 'Salvar nos favoritos',
                onPressed: () => store.alternar(receita),
                icon: Icon(
                  favorito ? Icons.favorite : Icons.favorite_border,
                  color: favorito ? Tema.vermelho : Tema.verdeEscuro,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Capa(url: receita.imagemUrl),
              const SizedBox(height: 20),
              Text(
                receita.nome,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 6),
              _Subtitulo(receita: receita),
              const SizedBox(height: 16),
              _LinhaChips(receita: receita, store: store),
              const SizedBox(height: 24),
              const _TituloSecao(titulo: 'Ingredientes'),
              const SizedBox(height: 8),
              _ListaIngredientes(itens: receita.ingredientes),
              const SizedBox(height: 24),
              const _TituloSecao(titulo: 'Modo de preparo'),
              const SizedBox(height: 8),
              _ListaPassos(itens: receita.instrucoes),
              const SizedBox(height: 16),
              const Text(
                'Role para ler todos os ingredientes e passos.',
                style: TextStyle(color: Tema.textoSecundario, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Capa extends StatelessWidget {
  final String? url;

  const _Capa({required this.url});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Container(
          color: Tema.verdeClaro,
          child: _conteudo(),
        ),
      ),
    );
  }

  Widget _conteudo() {
    final link = url;
    if (link == null || link.isEmpty) {
      return const _CapaFallback();
    }
    return Image.network(
      link,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progresso) {
        if (progresso == null) return child;
        return const Center(
          child: CircularProgressIndicator(color: Tema.verdeEscuro),
        );
      },
      errorBuilder: (context, error, stack) => const _CapaFallback(),
    );
  }
}

class _CapaFallback extends StatelessWidget {
  const _CapaFallback();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.restaurant_menu,
        size: 64,
        color: Tema.verdeEscuro,
      ),
    );
  }
}

class _Subtitulo extends StatelessWidget {
  final Receita receita;

  const _Subtitulo({required this.receita});

  @override
  Widget build(BuildContext context) {
    final partes = <String>[];
    final cozinha = receita.cozinha;
    if (cozinha != null && cozinha.isNotEmpty) partes.add(cozinha);
    final dificuldade = receita.dificuldade;
    if (dificuldade != null && dificuldade.isNotEmpty) partes.add(dificuldade);
    final avaliacao = receita.avaliacao;
    if (avaliacao != null) {
      partes.add('${avaliacao.toStringAsFixed(1).replaceAll('.', ',')} / 5');
    }
    if (partes.isEmpty) return const SizedBox.shrink();
    return Text(
      partes.join(' • '),
      style: const TextStyle(color: Tema.textoSecundario, fontSize: 14),
    );
  }
}

class _LinhaChips extends StatelessWidget {
  final Receita receita;
  final FavoritosStore store;

  const _LinhaChips({required this.receita, required this.store});

  @override
  Widget build(BuildContext context) {
    final tempo = receita.tempoTotalMin;
    final porcoes = receita.porcoes;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final favorito = store.contem(receita.id);
        final chips = <Widget>[];
        if (tempo != null && tempo > 0) {
          chips.add(_ChipInfo(
            destaque: '$tempo min',
            legenda: 'tempo total',
          ));
        }
        if (porcoes != null && porcoes > 0) {
          chips.add(_ChipInfo(
            destaque: '$porcoes',
            legenda: porcoes == 1 ? 'porção' : 'porções',
          ));
        }
        chips.add(_ChipInfo(
          destaque: favorito ? 'Salva' : 'Salvar',
          legenda: favorito ? 'nos favoritos' : 'nos favoritos',
        ));
        return Row(
          children: [
            for (var i = 0; i < chips.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: chips[i]),
            ],
          ],
        );
      },
    );
  }
}

class _ChipInfo extends StatelessWidget {
  final String destaque;
  final String legenda;

  const _ChipInfo({required this.destaque, required this.legenda});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Tema.verdeClaro,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            destaque,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Tema.verdeEscuro,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            legenda,
            style: const TextStyle(fontSize: 12, color: Tema.verdeEscuro),
          ),
        ],
      ),
    );
  }
}

class _TituloSecao extends StatelessWidget {
  final String titulo;

  const _TituloSecao({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Text(
      titulo,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Tema.verdeEscuro,
      ),
    );
  }
}

class _ListaIngredientes extends StatelessWidget {
  final List<String> itens;

  const _ListaIngredientes({required this.itens});

  @override
  Widget build(BuildContext context) {
    if (itens.isEmpty) {
      return const Text(
        'Ingredientes não informados.',
        style: TextStyle(color: Tema.textoSecundario),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in itens)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6, right: 10),
                  child: Icon(
                    Icons.circle,
                    size: 6,
                    color: Tema.verdeEscuro,
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(fontSize: 15, color: Tema.verdeEscuro),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ListaPassos extends StatelessWidget {
  final List<String> itens;

  const _ListaPassos({required this.itens});

  @override
  Widget build(BuildContext context) {
    if (itens.isEmpty) {
      return const Text(
        'Instruções não informadas.',
        style: TextStyle(color: Tema.textoSecundario),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < itens.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Tema.verdeEscuro,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      itens[i],
                      style: const TextStyle(
                        fontSize: 15,
                        color: Tema.verdeEscuro,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
