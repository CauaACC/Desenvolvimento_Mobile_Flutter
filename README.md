# Saborê

Aplicativo mobile em Flutter para descobrir receitas, pesquisar por nome, ler
ingredientes e instruções e salvar favoritos durante a sessão. Os dados vêm da
API pública **DummyJSON Recipes** (`https://dummyjson.com/recipes`).

## Funcionalidades

- **Explorar** - carrega a listagem de receitas da API na abertura e exibe
  nome, imagem (com alternativa visual em caso de falha), tempo total,
  dificuldade e avaliação.
- **Pesquisa remota** - usa `GET /recipes/search?q=`, ignora espaços externos,
  recusa consulta vazia, mostra resultados em cartões e permite limpar a busca
  ou voltar à listagem.
- **Detalhes** - mostra imagem, culinária, dificuldade, avaliação, tempo total,
  porções, status de favorito, ingredientes e passos numerados com rolagem.
- **Favoritos em memória** - fonte única de verdade entre as telas
  (`FavoritosStore`), sem duplicatas, com adição e remoção pelo coração em
  cartões e no topo da tela de detalhes.
- **Carregamento** - esqueletos e spinner enquanto busca; botão de pesquisa
  desabilitado para evitar consultas concorrentes.
- **Erros** - mensagens compreensíveis para falha de rede, status HTTP de erro,
  timeout e corpo inválido, com ação "Tentar novamente".
- **Ausência de resultados** - distingue busca vazia, pesquisa sem
  correspondência e favoritos vazios, cada um com ação própria.
- **Navegação** - abas Explorar / Favoritos no rodapé; pesquisa e detalhes
  abertas em rotas separadas preservando o contexto da consulta.

## Estrutura

```
lib/
├── main.dart              # Entrada do app
├── Principal.dart         # MaterialApp, tema verde e rotas
├── Tema.dart              # Paleta de cores do Saborê
├── HomePage.dart          # Shell com BottomNavigationBar + aba Explorar
├── PesquisaReceita.dart   # Tela de pesquisa (consumo remoto)
├── DetalheReceita.dart    # Tela de detalhes da receita
├── FavoritasReceitas.dart # Aba Favoritos
├── CartaoReceita.dart     # Cartão reutilizável com imagem/fallback
├── Receita.dart           # Modelo tipado das receitas
├── ApiService.dart        # Cliente HTTP da DummyJSON Recipes
└── FavoritosStore.dart    # ChangeNotifier dos favoritos (sessão)
```

### Opção de integração escolhida

A listagem (`GET /recipes`) já devolve todos os campos usados em detalhes
(ingredientes, instruções, tempos, imagem, etc.). Para evitar uma segunda
requisição quando o usuário abre uma receita, a tela de detalhes reaproveita
o objeto `Receita` recebido via `Navigator.pushNamed('/detalhe', arguments:)`.

## Dependências

- `http: ^1.2.2` - cliente HTTP para consumo da DummyJSON Recipes.
- `cupertino_icons: ^1.0.8` - ícones padrão.

## SDK

- Dart SDK: `^3.5.0`
- Flutter: canal estável compatível com Dart 3.5+.

## Como executar

1. Instale as dependências:
   ```
   flutter pub get
   ```
2. Garanta um emulador ou dispositivo Android/iOS conectado.
3. Rode o app:
   ```
   flutter run
   ```

> O `AndroidManifest.xml` já declara `android.permission.INTERNET`, necessária
> para builds de release acessarem a API.
