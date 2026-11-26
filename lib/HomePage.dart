// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'package:sabore/ApiService.dart';
import 'package:sabore/CartaoReceita.dart';
import 'package:sabore/FavoritasReceitas.dart';
import 'package:sabore/Receita.dart';
import 'package:sabore/Tema.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _abaAtual = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _abaAtual,
          children: [
            const _AbaExplorar(),
            FavoritasReceitas(
              aoIrParaExplorar: () => setState(() => _abaAtual = 0),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _abaAtual,
        onTap: (indice) => setState(() => _abaAtual = indice),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Explorar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}

class _AbaExplorar extends StatefulWidget {
  const _AbaExplorar();

  @override
  State<_AbaExplorar> createState() => _AbaExplorarState();
}

class _AbaExplorarState extends State<_AbaExplorar> {
  final ApiService _api = ApiService();

  Future<List<Receita>>? _futuro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  void _carregar() {
    setState(() {
      _futuro = _api.listarReceitas();
    });
  }

  void _abrirPesquisa() {
    Navigator.of(context).pushNamed('/pesquisa');
  }

  void _abrirDetalhe(Receita receita) {
    Navigator.of(context).pushNamed('/detalhe', arguments: receita);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: Tema.verdeEscuro,
      onRefresh: () async => _carregar(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CabecalhoSabore(),
            const SizedBox(height: 16),
            Text('Receitas', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 4),
            const Text(
              'Pesquise uma receita pelo nome.',
              style: TextStyle(color: Tema.textoSecundario),
            ),
            const SizedBox(height: 16),
            _CampoAbrirPesquisa(aoTocar: _abrirPesquisa),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _abrirPesquisa,
                child: const Text('Buscar receitas'),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Receitas disponíveis',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            const Text(
              'Selecione uma receita para ver o preparo.',
              style: TextStyle(color: Tema.textoSecundario),
            ),
            const SizedBox(height: 12),
            _ConteudoExplorar(
              futuro: _futuro,
              aoTentarNovamente: _carregar,
              aoAbrirDetalhe: _abrirDetalhe,
            ),
          ],
        ),
      ),
    );
  }
}

class CabecalhoSabore extends StatelessWidget {
  const CabecalhoSabore({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saborê',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Divider(color: Tema.cinzaBorda, height: 1),
      ],
    );
  }
}

class _CampoAbrirPesquisa extends StatelessWidget {
  final VoidCallback aoTocar;

  const _CampoAbrirPesquisa({required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: aoTocar,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Tema.cinzaBorda),
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: Tema.textoSecundario),
            SizedBox(width: 12),
            Text(
              'Buscar pelo nome',
              style: TextStyle(color: Tema.textoSecundario, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConteudoExplorar extends StatelessWidget {
  final Future<List<Receita>>? futuro;
  final VoidCallback aoTentarNovamente;
  final void Function(Receita) aoAbrirDetalhe;

  const _ConteudoExplorar({
    required this.futuro,
    required this.aoTentarNovamente,
    required this.aoAbrirDetalhe,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Receita>>(
      future: futuro,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const CarregandoReceitas();
        }
        if (snapshot.hasError) {
          return ErroCarregamento(
            mensagem: snapshot.error is ApiException
                ? (snapshot.error as ApiException).mensagem
                : 'Não foi possível carregar as receitas.',
            aoTentarNovamente: aoTentarNovamente,
          );
        }
        final receitas = snapshot.data ?? const <Receita>[];
        if (receitas.isEmpty) {
          return const _ListaVazia(
            mensagem: 'Nenhuma receita disponível no momento.',
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: receitas.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final receita = receitas[index];
            return CartaoReceita(
              receita: receita,
              aoTocar: () => aoAbrirDetalhe(receita),
            );
          },
        );
      },
    );
  }
}

class _ListaVazia extends StatelessWidget {
  final String mensagem;

  const _ListaVazia({required this.mensagem});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Text(
          mensagem,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Tema.textoSecundario),
        ),
      ),
    );
  }
}

class CarregandoReceitas extends StatelessWidget {
  const CarregandoReceitas({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _EsqueletoCartao(),
        SizedBox(height: 12),
        _EsqueletoCartao(),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Tema.verdeEscuro,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Carregando receitas…',
              style: TextStyle(color: Tema.textoSecundario),
            ),
          ],
        ),
      ],
    );
  }
}

class _EsqueletoCartao extends StatelessWidget {
  const _EsqueletoCartao();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Tema.cinzaBorda),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Tema.verdeClaro,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  width: 180,
                  color: Tema.verdeClaro,
                ),
                const SizedBox(height: 8),
                Container(
                  height: 10,
                  width: 120,
                  color: Tema.verdeClaro,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ErroCarregamento extends StatelessWidget {
  final String mensagem;
  final VoidCallback aoTentarNovamente;

  const ErroCarregamento({
    super.key,
    required this.mensagem,
    required this.aoTentarNovamente,
  });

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
            child: const Icon(Icons.priority_high, color: Tema.verdeEscuro),
          ),
          const SizedBox(height: 16),
          const Text(
            'Não foi possível carregar as receitas.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Tema.verdeEscuro,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            mensagem,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Tema.textoSecundario),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: aoTentarNovamente,
              child: const Text('Tentar novamente'),
            ),
          ),
        ],
      ),
    );
  }
}
