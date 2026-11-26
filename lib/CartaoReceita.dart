// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'package:sabore/FavoritosStore.dart';
import 'package:sabore/Receita.dart';
import 'package:sabore/Tema.dart';

class CartaoReceita extends StatelessWidget {
  final Receita receita;
  final VoidCallback? aoTocar;
  final bool mostrarFavorito;

  const CartaoReceita({
    super.key,
    required this.receita,
    this.aoTocar,
    this.mostrarFavorito = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: aoTocar,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Tema.cinzaBorda),
          ),
          child: Row(
            children: [
              _MiniaturaReceita(url: receita.imagemUrl),
              const SizedBox(width: 12),
              Expanded(child: _InfoReceita(receita: receita)),
              if (mostrarFavorito)
                _BotaoFavorito(receita: receita),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniaturaReceita extends StatelessWidget {
  final String? url;

  const _MiniaturaReceita({required this.url});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 64,
        height: 64,
        color: Tema.verdeClaro,
        child: _conteudoImagem(),
      ),
    );
  }

  Widget _conteudoImagem() {
    final link = url;
    if (link == null || link.isEmpty) {
      return const _ImagemFallback();
    }
    return Image.network(
      link,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progresso) {
        if (progresso == null) return child;
        return const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Tema.verdeEscuro,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stack) => const _ImagemFallback(),
    );
  }
}

class _ImagemFallback extends StatelessWidget {
  const _ImagemFallback();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.restaurant_menu,
        color: Tema.verdeEscuro,
        size: 28,
      ),
    );
  }
}

class _InfoReceita extends StatelessWidget {
  final Receita receita;

  const _InfoReceita({required this.receita});

  @override
  Widget build(BuildContext context) {
    final partesSubtitulo = <String>[];
    final tempo = receita.tempoTotalMin;
    if (tempo != null && tempo > 0) {
      partesSubtitulo.add('$tempo min');
    }
    final dificuldade = receita.dificuldade;
    if (dificuldade != null && dificuldade.isNotEmpty) {
      partesSubtitulo.add(dificuldade);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          receita.nome,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Tema.verdeEscuro,
          ),
        ),
        if (partesSubtitulo.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            partesSubtitulo.join(' • '),
            style: const TextStyle(
              fontSize: 13,
              color: Tema.textoSecundario,
            ),
          ),
        ],
        if (receita.avaliacao != null) ...[
          const SizedBox(height: 4),
          Text(
            '${_formatarAvaliacao(receita.avaliacao!)} / 5',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Tema.verdeEscuro,
            ),
          ),
        ],
      ],
    );
  }

  String _formatarAvaliacao(num valor) {
    final texto = valor.toStringAsFixed(1).replaceAll('.', ',');
    return texto;
  }
}

class _BotaoFavorito extends StatelessWidget {
  final Receita receita;

  const _BotaoFavorito({required this.receita});

  @override
  Widget build(BuildContext context) {
    final store = FavoritosStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final favorito = store.contem(receita.id);
        return IconButton(
          tooltip: favorito ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
          onPressed: () => store.alternar(receita),
          icon: Icon(
            favorito ? Icons.favorite : Icons.favorite_border,
            color: favorito ? Tema.vermelho : Tema.verdeEscuro,
          ),
        );
      },
    );
  }
}
