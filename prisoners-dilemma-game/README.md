# Projeto do Jogo do Prisioneiro

Este projeto é uma implementação do Jogo do Prisioneiro, onde dois jogadores podem escolher entre cooperar ou trair. O jogo é desenvolvido utilizando Flutter para o frontend e TypeScript para o backend, com suporte a contêineres Docker.

## Estrutura do Projeto

O projeto é dividido em duas partes principais: o aplicativo Flutter (`flutter_app`) e o backend (`backend`).

### Flutter App

- **`lib/main.dart`**: Ponto de entrada da aplicação Flutter.
- **`lib/screens/game_screen.dart`**: Tela principal do jogo, onde os usuários interagem.
- **`lib/models/round_result.dart`**: Modelo que representa o resultado de uma rodada do jogo.
- **`lib/services/api_service.dart`**: Serviço que gerencia as chamadas HTTP para o backend.
- **`test/widget_test.dart`**: Testes de widget para garantir a funcionalidade da interface.
- **`pubspec.yaml`**: Configuração do Flutter, incluindo dependências.
- **`analysis_options.yaml`**: Opções de análise do Dart.

### Backend

- **`src/app.ts`**: Ponto de entrada da aplicação backend, configurando o servidor e as rotas.
- **`src/routes/game.routes.ts`**: Rotas relacionadas ao jogo.
- **`src/controllers/game.controller.ts`**: Lógica do controlador do jogo.
- **`src/types/index.ts`**: Tipos utilizados no backend.
- **`package.json`**: Configuração do npm para o backend.
- **`tsconfig.json`**: Configuração do TypeScript.
- **`Dockerfile`**: Instruções para construir a imagem Docker do backend.

### Docker

- **`docker-compose.yml`**: Orquestra os serviços do Docker para o frontend e backend.

## Instruções de Instalação

1. Clone o repositório:
   ```
   git clone <URL_DO_REPOSITORIO>
   cd prisoners-dilemma-game
   ```

2. Para o frontend:
   - Navegue até a pasta `flutter_app` e execute:
     ```
     flutter pub get
     flutter run
     ```

3. Para o backend:
   - Navegue até a pasta `backend` e execute:
     ```
     npm install
     npm run build
     ```

4. Para executar ambos os serviços com Docker:
   ```
   docker-compose up --build
   ```

## Contribuições

Contribuições são bem-vindas! Sinta-se à vontade para abrir issues ou pull requests.

## Licença

Este projeto está licenciado sob a MIT License. Veja o arquivo LICENSE para mais detalhes.