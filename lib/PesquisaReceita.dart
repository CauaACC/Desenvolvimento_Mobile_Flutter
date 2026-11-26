// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'package:sabore/ApiService.dart';
import 'package:sabore/CartaoReceita.dart';
import 'package:sabore/HomePage.dart';
import 'package:sabore/Receita.dart';
import 'package:sabore/Tema.dart';

class PesquisaReceita extends StatefulWidget {
  const PesquisaReceita({super.key});

  @override
  State<PesquisaReceita> createState() => _PesquisaReceitaState();
}

class _PesquisaReceitaState extends State<PesquisaReceita> {
  final ApiService _api = ApiService();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  String? _erro;
  String? _termoAtual;
  List<Receita>? _resultados;
  bool _carregando = false;
  String? _erroApi;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pesquisar() async {
    if (_carregando) return;

    final termo = _controller.text.trim();
    if (termo.isEmpty) {
      setState(() {
        _erro = 'Digite um nome para pesquisar.';
        _termoAtual = null;
        _resultados = null;
        _erroApi = null;
      });
      _focusNode.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _erro = null;
      _termoAtual = termo;
      _carregando = true;
      _erroApi = null;
    });

    try {
      final resultados = await _api.pesquisarReceitas(termo);
      if (!mounted) return;
      setState(() {
        _resultados = resultados;
        _carregando = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erroApi = e.mensagem;
        _resultados = null;
      });
    }
  }

  void _limparPesquisa() {
    _controller.clear();
    setState(() {
      _erro = null;
      _termoAtual = null;
      _resultados = null;
      _erroApi = null;
    });
    _focusNode.requestFocus();
  }

  void _verTodas() {
    Navigator.of(context).pop();
  }

  void _abrirDetalhe(Receita receita) {
    Navigator.of(context).pushNamed('/detalhe', arguments: receita);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisar receitas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_termoAtual == null && !_carregando)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Qual receita você procura?',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              _formulario(context),
              const SizedBox(height: 20),
              _corpo(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formulario(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Nome da receita',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Tema.verdeEscuro,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          enabled: !_carregando,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _pesquisar(),
          decoration: InputDecoration(
            hintText: 'Buscar pelo nome',
            prefixIcon: const Icon(Icons.search, color: Tema.textoSecundario),
            errorText: _erro,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _carregando ? null : _pesquisar,
            child: _carregando
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Pesquisar'),
          ),
        ),
        if (_termoAtual == null && _erro == null) ...[
          const SizedBox(height: 12),
          const Text(
            'Você pode buscar por parte do nome da receita.',
            style: TextStyle(color: Tema.textoSecundario, fontSize: 13),
          ),
        ],
      ],
    );
  }

  Widget _corpo(BuildContext context) {
    if (_carregando) {
      return const CarregandoReceitas();
    }
    if (_erroApi != null) {
      return ErroCarregamento(
        mensagem: _erroApi!,
        aoTentarNovamente: _pesquisar,
      );
    }
    final termo = _termoAtual;
    final resultados = _resultados;
    if (termo == null || resultados == null) {
      return const SizedBox.shrink();
    }
    if (resultados.isEmpty) {
      return _SemResultados(
        aoAlterarPesquisa: () => _focusNode.requestFocus(),
        aoVerTodas: _verTodas,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resultados para "$termo"',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Tema.verdeEscuro,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Toque na receita para ver o preparo.',
          style: TextStyle(color: Tema.textoSecundario),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: resultados.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final receita = resultados[index];
            return CartaoReceita(
              receita: receita,
              aoTocar: () => _abrirDetalhe(receita),
            );
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: _limparPesquisa,
          child: const Text('Limpar pesquisa'),
        ),
      ],
    );
  }
}

class _SemResultados extends StatelessWidget {
  final VoidCallback aoAlterarPesquisa;
  final VoidCallback aoVerTodas;

  const _SemResultados({
    required this.aoAlterarPesquisa,
    required this.aoVerTodas,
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
            child: const Icon(Icons.search, color: Tema.verdeEscuro),
          ),
          const SizedBox(height: 16),
          const Text(
            'Nenhum resultado',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Tema.verdeEscuro,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Não encontramos receitas para esse nome. Tente outro termo.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Tema.textoSecundario),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: aoAlterarPesquisa,
              child: const Text('Alterar pesquisa'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: aoVerTodas,
            child: const Text(
              'Ver todas as receitas',
              style: TextStyle(
                color: Tema.verdeEscuro,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
