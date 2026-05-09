# Prisoner's Dilemma Backend

Este repositório contém o backend para o jogo do Dilema do Prisioneiro, que permite a criação e gerenciamento de partidas entre jogadores. O backend é construído utilizando TypeScript e Node.js, e é projetado para suportar múltiplas partidas simultâneas, além de fornecer um console de administração para gerenciar as partidas e gerar códigos para os participantes.

## Estrutura do Projeto

- **src/**: Contém o código fonte do backend.
  - **app.ts**: Ponto de entrada do servidor.
  - **config/**: Configurações do ambiente.
  - **controllers/**: Controladores que gerenciam a lógica de negócios.
  - **routes/**: Definições das rotas da API.
  - **services/**: Serviços que encapsulam a lógica de negócios.
  - **sockets/**: Gerenciamento de conexões WebSocket.
  - **repositories/**: Repositórios que interagem com os dados.
  - **models/**: Modelos que representam as entidades do jogo.
  - **types/**: Definições de tipos utilizados no backend.

## Funcionalidades

- **Criação de Partidas**: Permite que administradores criem novas partidas.
- **Geração de Códigos**: Gera códigos únicos para que os jogadores possam se juntar às partidas.
- **Monitoramento em Tempo Real**: Permite que administradores acompanhem o andamento das partidas em tempo real.
- **Comunicação em Tempo Real**: Utiliza WebSockets para comunicação instantânea entre jogadores e o servidor.

## Como Executar o Projeto

1. **Clone o repositório**:
   ```
   git clone <URL_DO_REPOSITORIO>
   cd prisoners-dilemma-platform/backend
   ```

2. **Instale as dependências**:
   ```
   npm install
   ```

3. **Configure as variáveis de ambiente**:
   Renomeie o arquivo `.env.example` para `.env` e configure as variáveis conforme necessário.

4. **Execute o servidor**:
   ```
   npm run start
   ```

## Docker

O projeto pode ser executado em um contêiner Docker. Para isso, utilize o Dockerfile incluído no repositório.

### Construir a Imagem Docker

```
docker build -t prisoners-dilemma-backend .
```

### Executar o Contêiner

```
docker run -p 8080:8080 prisoners-dilemma-backend
```

## Testes

Os testes para a lógica do motor do jogo estão localizados na pasta `test/`. Para executar os testes, utilize o seguinte comando:

```
npm run test
```

## Contribuição

Contribuições são bem-vindas! Sinta-se à vontade para abrir issues ou pull requests.

## Licença

Este projeto está licenciado sob a MIT License. Veja o arquivo LICENSE para mais detalhes.