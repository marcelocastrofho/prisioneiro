# 📖 DOCUMENTAÇÃO TÉCNICA — PLATAFORMA DO DILEMA DO PRISIONEIRO

## 1. VISÃO GERAL DO PROJETO

### 1.1 Descrição
Plataforma interativa para execução do jogo "Dilema do Prisioneiro", clássico experimento da Teoria dos Jogos. O sistema permite que dois jogadores façam escolhas simultâneas (Cooperar ou Trair) sem conhecimento da escolha do outro, com resultados determinados por matriz de payoffs predefinida.

### 1.2 Objetivo do Sistema
- Criar partidas gerenciadas por administrador
- Permitir que jogadores façam escolhas simultâneas
- Calcular resultados automaticamente conforme regras do dilema
- Exibir resultados em tempo real para espectadores

---

## 2. ARQUITETURA DO SISTEMA

### 2.1 Visão de Alto Nível

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           ARQUITETURA DA PLATAFORMA                         │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌──────────────────┐    ┌──────────────────┐    ┌──────────────────┐    │
│  │   ADMIN APP      │    │   PLAYER APP     │    │  SPECTATOR APP  │    │
│  │   (Porta 3000)    │    │   (Porta 3001)   │    │  (Porta 3003)    │    │
│  │                  │    │                  │    │                  │    │
│  │  Flutter Web     │    │  Flutter Web     │    │  Flutter Web     │    │
│  └────────┬─────────┘    └────────┬─────────┘    └────────┬─────────┘    │
│           │                      │                      │               │
│           └──────────────────────┼──────────────────────┘               │
│                                  │                                        │
│                                  ▼                                        │
│                    ┌─────────────────────────────┐                       │
│                    │         BACKEND             │                       │
│                    │       (Porta 8080)           │                       │
│                    │                             │                       │
│                    │  • API REST (Express)       │                       │
│                    │  • WebSocket (Socket.IO)    │                       │
│                    │  • Lógica de Negócio        │                       │
│                    │  • Armazenamento em Memória │                       │
│                    └─────────────┬───────────────┘                       │
│                                  │                                        │
│                    ┌─────────────┴───────────────┐                       │
│                    │                             │                       │
│                    ▼                             ▼                       │
│          ┌─────────────────┐          ┌─────────────────┐              │
│          │   PostgreSQL    │          │      Docker     │              │
│          │   (Database)   │          │    Compose      │              │
│          └─────────────────┘          └─────────────────┘              │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. CAMADAS DE SOFTWARE

### 3.1 Camada de Apresentação (Frontend — Flutter)

#### 3.1.1 Admin App (Aplicativo de Administração)
- **Porta:** 3000
- **Frameworks:** Flutter, Provider/Bloc
- **Funcionalidades:**
  - Criar novas partidas com código único
  - Listar todas as partidas ativas
  - Gerenciar jogadores (adicionar/remover)
  - Visualizar resultados em tempo real
  - Reiniciar/partidas
  - Encerrar partidas

#### 3.1.2 Player App (Aplicativo do Jogador)
- **Porta:** 3001
- **Frameworks:** Flutter, Provider/Bloc
- **Funcionalidades:**
  - Entrar em partida via código
  - Fazer escolha (Cooperar/Trair)
  - Visualizar resultado após ambos jogarem
  - Receber notificações em tempo real

#### 3.1.3 Spectator App (Aplicativo de Espectador)
- **Porta:** 3003
- **Frameworks:** Flutter, Provider/Bloc
- **Funcionalidades:**
  - Acompanhar partidas em tempo real
  - Ver histórico de resultados
  - Visualizar matrix de resultados

#### 3.1.4 Tecnologías do Frontend
```yaml
dependencies:
  - flutter (sdk)
  - http (comunicação HTTP)
  - provider (gerenciamento de estado)
  - flutter_bloc (padrão BLoC)
  - socket_io_client (WebSocket)
  - shared_preferences (armazenamento local)
```

---

### 3.2 Camada de Aplicação e Lógica de Negócio (Backend)

#### 3.2.1 Visão Geral
O backend é uma aplicação **Node.js** com **Express** e **TypeScript**, utilizando **Socket.IO** para comunicação em tempo real. Atualmente, toda a lógica está implementada em um único arquivo (`app.ts`), mas segue uma estrutura modular implícita.

#### 3.2.2 Stack Tecnológico
```json
{
  "dependencies": {
    "express": "^4.19.2",
    "socket.io": "^4.8.1",
    "body-parser": "^1.20.2",
    "cors": "^2.8.5",
    "typescript": "^5.4.5",
    "ts-node": "^10.9.2",
    "uuid": "^11.0.3"
  }
}
```

#### 3.2.3 Endpoints da API REST

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| GET | `/` | health check do serviço |
| GET | `/matches` | Listar todas as partidas |
| POST | `/matches` | Criar nova partida |
| GET | `/matches/:code/state` | Consultar estado de uma partida |
| POST | `/matches/join` | Jogador entra na partida |
| POST | `/matches/move` | Jogador faz sua jogada |
| POST | `/matches/:code/reset` | Reiniciar partida |
| POST | `/matches/:code/finish` | Encerrar partida |
| DELETE | `/matches/:code` | Excluir partida |

#### 3.2.4 Eventos WebSocket (Socket.IO)

| Evento | Direção | Descrição |
|--------|---------|-----------|
| `join_match` | Client → Server | Jogador entra em uma sala |
| `match_update` | Server → Client | Atualização de estado da partida |
| `matches_update` | Server → Client | Atualização da lista de partidas |
| `match_deleted` | Server → Server | Notificação de exclusão |

#### 3.2.5 Lógica do Motor de Jogo (Game Engine)

O cálculo de resultados segue a matriz de payoffs clássica:

```
                    Jogador B
                  Cala    Confessa
Jogador A  Cala    [1,1]   [10,0]
          Confessa [0,10]  [5,5]
```

**Regras de Pontuação:**
- **Ambos cooperam (Cala/Cala):** 1 ano para cada
- **Ambos traem (Confessa/Confessa):** 5 anos para cada
- **Um coopera e outro trai:** Traidor fica livre (0), Cooperador pega 10 anos

#### 3.2.6 Estrutura de Dados (Modelos)

```typescript
type Move = 'cooperate' | 'betray';
type MatchStatus = 'waiting' | 'in_progress' | 'finished';

type Match = {
  id: string;           // UUID único
  code: string;        // Código visível (6 caracteres)
  players: string[];    // IDs dos jogadores (máx 2)
  moves: Record<string, Move>;  // Jogadas dos jogadores
  status: MatchStatus;  // Estado atual
  result?: MatchResult; // Resultado final
};
```

---

### 3.3 Camada de Dados

#### 3.3.1 Armazenamento Atual
O sistema utiliza **armazenamento em memória** (in-memory) através de um `Map` JavaScript:
```typescript
const matches = new Map<string, Match>();
```

#### 3.3.2 Persistência Configurada (não utilizada)
O Docker Compose configura um banco **PostgreSQL** com as seguintes características:
- **Imagem:** `postgres:16-alpine`
- **Database:** `prisoners_dilemma`
- **Credenciais:** `postgres:postgres`
- **Volume:** Persistência em `db_data`

**Nota:** O código atual não implementa a conexão com o banco de dados. O PostgreSQL está configurado mas não utilizado.

---

### 3.4 Camada de Infraestrutura

#### 3.4.1 Docker Compose

O ecossistema é orquestrado pelo Docker Compose com 4 serviços:

```yaml
services:
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: prisoners_dilemma
      POSTGRES_PASSWORD: postgres
    volumes:
      - db_data:/var/lib/postgresql/data
    networks:
      - game_net

  backend:
    build: ./backend
    ports:
      - "8080:8080"
    depends_on:
      - db
    networks:
      - game_net

  admin_app:
    build: ./apps/admin_flutter_app
    ports:
      - "3000:80"
    networks:
      - game_net

  player_app:
    build: ./apps/player_flutter_app
    ports:
      - "3001:80"
    networks:
      - game_net
```

#### 3.4.2 Containerização

**Backend (Node.js):**
```dockerfile
FROM node:20-alpine
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm install
COPY . .
EXPOSE 8080
CMD ["npm", "start"]
```

**Frontend (Flutter Web):**
```dockerfile
FROM ghcr.io/cirruslabs/flutter:stable as build
RUN flutter build web --release
FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

---

## 4. FLUXO DE FUNCIONAMENTO

### 4.1 Fluxo de Criação de Partida
```
1. Administrador acessa Admin App (localhost:3000)
2. Clica em "Criar Partida"
3. Backend gera código único (6 caracteres alfanuméricos)
4. Administrador compartilha links com jogadores
```

### 4.2 Fluxo de Jogo
```
1. Jogador 1 acessa Player App (localhost:3001)
2. Jogador 1 entra com código da partida
3. Jogador 2 faz o mesmo
4. Quando ambos entram, status = 'in_progress'
5. Jogador 1 escolhe "Cooperar" ou "Trair"
6. Jogador 2 escolhe "Cooperar" ou "Trair"
7. Backend calcula resultado automaticamente
8. Ambos recebem resultado em tempo real
9. Status = 'finished'
```

---

## 5. MATRIZ DE PAYOFFS (REGRAS DO JOGO)

| Jogador A \ Jogador B | 🤐 Cala | 🗣️ Confessa |
|----------------------|---------|--------------|
| 🤐 Cala | A: 1 ano / B: 1 ano | A: 10 anos / B: Livre |
| 🗣️ Confessa | A: Livre / B: 10 anos | A: 5 anos / B: 5 anos |

---

## 6. ARQUITETURA DE REDE

### 6.1 Configuração de Portas

| Serviço | Porta Externa | Porta Interna | Protocolo |
|---------|---------------|---------------|-----------|
| Backend | 8080 | 8080 | HTTP + WebSocket |
| Admin App | 3000 | 80 (HTTP) | HTTP |
| Player App | 3001 | 80 (HTTP) | HTTP |
| Spectator App | 3003 | 80 (HTTP) | HTTP |
| PostgreSQL | - | 5432 | TCP |

### 6.2 Rede Docker
- **Nome:** game_net
- **Tipo:** Bridge padrão do Docker Compose

### 6.3 CORS Configurado
O backend permite conexões de origens locais:
- localhost:*
- 127.0.0.1:*
- 192.168.x.x:*
- 10.x.x.x:*
- 172.16-31.x.x:*

---

## 7. SEGURANÇA

### 7.1 Medidas Implementadas
- **Validação de entrada:** Verificação de tipos e obrigatoriedade de campos
- **CORS:** Restrição de origens permitidas
- **Validação de jogadas:** Apenas valores 'cooperate' ou 'betray' são aceitos
- **Controle de estado:** Impossível jogar em partidas finalizadas
- **Limite de jogadores:** Máximo 2 jogadores por partida

---

## 8. ESCALABILIDADE E LIMITAÇÕES

### 8.1 Limitações Atuais
- Armazenamento em memória (partidas perdidas ao reiniciar backend)
- Banco PostgreSQL configurado mas não utilizado
- Sem autenticação de usuários
- Sem persistência de histórico de partidas

### 8.2 Possíveis Melhorias
- Integrar PostgreSQL para persistência
- Adicionar sistema de autenticação
- Implementar ranking de jogadores
- Adicionar modo iterado (múltiplas rodadas)
- Implementar estratégias de IA

---

## 9. PROMPTS PARA CRIAÇÃO DE IMAGENS

### 9.1 Prompt para Arquitetura Física

Crie um diagrama de arquitetura física detalhado para uma plataforma web de jogo "Dilema do Prisioneiro". O diagrama deve mostrar:

1. Três aplicações Flutter Web separadas rodando em containers Docker (Admin App na porta 3000, Player App na porta 3001, Spectator App na porta 3003)
2. Um backend Node.js/Express com Socket.IO rodando em container Docker na porta 8080
3. Um banco de dados PostgreSQL em container Docker
4. Todos os serviços conectados via rede Docker interna chamada "game_net"
5. Usuários acessando os apps via navegador web através de portas expostas
6. seta indicando a comunicação entre apps e backend via HTTP e WebSocket

Estilo: diagrama de arquitetura de infraestrutura, fundo azul escuro, ícones consistentes, layout horizontal com backend centralizado, conexões com linhas tracejadas para protocolos, rótulos claros para portas e tecnologias.

---

### 9.2 Prompt para Arquitetura de Software

Crie um diagrama de arquitetura de software em camadas para uma plataforma de jogo "Dilema do Prisioneiro". O diagrama deve mostrar:

1. CAMADA DE APRESENTAÇÃO: Três aplicações Flutter Web (Admin, Player, Spectator) com componentes de UI, gerenciadores de estado (Provider/Bloc)
2. CAMADA DE API: Backend Node.js/Express com rotas REST (GET/POST /matches, /join, /move) e Socket.IO para eventos em tempo real
3. CAMADA DE LÓGICA DE NEGÓCIO: Game Engine service, Matchmaking service, Realtime service, Code Generator
4. CAMADA DE DADOS: Models (Match, Participant), Repositories, e PostgreSQL como persistência (configurado mas não utilizado)
5. Setas mostrando o fluxo de dados entre camadas de cima para baixo e respostas de baixo para cima
6. Destaque para a matriz de payoffs do dilema do prisioneiro na lógica de negócio

Estilo: diagrama de arquitetura de software enterprise, fundo branco, camadas horizontais empilhadas, cores distintas por camada (azul para presentation, verde para API, laranja para negócio, roxo para dados), boxes arredondados, setas de fluxo com rótulos.

---

### 9.3 Prompt para Fluxo de Dados

Crie um diagrama de sequência UML mostrando o fluxo completo de uma partida do Dilema do Prisioneiro. O diagrama deve mostrar:

1. Atores: Admin, Jogador 1, Jogador 2, Backend, Spectator
2. Sequência: Admin cria partida → Jogadores entram → Jogadores fazem escolhas → Backend calcula resultado → Todos recebem atualização
3. Eventos de Socket.IO: join_match, match_update, matches_update
4. Estados da partida: waiting → in_progress → finished
5. Matriz de resultados sendo aplicada

Estilo: diagrama de sequência UML, fundo claro, lifeline vertical para cada ator, mensagens horizontais com setas, retângulos de ativação, cores distintas por tipo de mensagem (criação, entrada, jogada, resultado).

---

## 10. RESUMO EXECUTIVO

| Aspecto | Detalhe |
|---------|---------|
| Arquitetura | Monolítica com serviços separados via Docker |
| Backend | Node.js + Express + TypeScript + Socket.IO |
| Frontend | Flutter Web (3 apps separados) |
| Banco de Dados | PostgreSQL (configurado, não utilizado) |
| Comunicação | REST API + WebSocket |
| Containerização | Docker + Docker Compose |
| Portas | 3000 (Admin), 3001 (Player), 3003 (Spectator), 8080 (Backend) |
| Estado Atual | Funcional, armazenamento em memória |

---

*Documentação gerada automaticamente para o projeto Dilema do Prisioneiro*
*Disciplina: SIF093 - Desenvolvimento de Aplicativos em Dispositivos Móveis*
*FHO - 2026*
