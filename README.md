# Pokedex Flutter

Aplicativo Pokedex desenvolvido em Flutter. O objetivo principal deste projeto e demonstrar praticas modernas de desenvolvimento mobile, gerenciamento de estado e consumo de APIs.

## Funcionalidades

- Consumo da PokeAPI: Busca assincrona de dados utilizando o pacote Dio.
- Filtro por Geracao: Suporte as Geracoes 1 e 2 com limites de carga eficientes.
- Busca Local: Pesquisa instantanea de Pokemons por nome ou ID dentro da geracao atual.
- Cores Dinamicas: Uso do pacote PaletteGenerator para extrair a cor dominante da imagem do Pokemon e aplica-la no fundo do cartao.
- Favoritos: Persistencia de dados local utilizando SharedPreferences para salvar Pokemons favoritos.
- Reprodutor de Audio: Integracao com o pacote AudioPlayers para reproduzir o som do Pokemon.

## Arquitetura

O projeto utiliza o padrao MVVM (Model-View-ViewModel) associado ao Provider:
- Models: Estrutura de dados do Pokemon.
- Repositories: Centralizacao das chamadas HTTP.
- ViewModels: Gerenciadores de estado que processam as regras de negocio e repassam os dados para a interface.
- Views: Telas reativas aos estados do ViewModel.

## Detalhes da Implementacao de Audio

Um desafio tecnico ao consumir a PokeAPI e o formato do arquivo de audio. A API fornece os sons nativamente no formato .ogg. O pacote audioplayers no Flutter utiliza os reprodutores de midia nativos de cada sistema operacional (como o AVFoundation no iOS). Muitos desses reprodutores nao possuem suporte nativo para transmissao de audio .ogg, o que causa falhas silenciosas na reproducao.

Para garantir compatibilidade universal sem a necessidade de conversores complexos no aplicativo, a solucao implementada foi contornar a limitacao da API gerando uma URL dinamica baseada no nome do Pokemon. Essa URL aponta para os servidores do Pokemon Showdown, que disponibilizam o mesmo arquivo de audio no formato .mp3. O formato .mp3 possui compatibilidade universal com os reprodutores nativos, resolvendo definitivamente as falhas de reproducao em todas as plataformas.

## Como Executar

1. Tenha o Flutter e o Dart instalados na sua maquina.
2. Clone este repositorio localmente.
3. Abra o terminal na pasta do projeto e execute o comando: flutter pub get
4. Inicie o aplicativo utilizando o comando: flutter run
