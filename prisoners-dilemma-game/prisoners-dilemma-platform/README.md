# 🔒 Dilema do Prisioneiro — Plataforma Interativa

## O que é o jogo?

O **Dilema do Prisioneiro** é um dos experimentos mais famosos da **Teoria dos Jogos**.  
Dois suspeitos são presos e interrogados separadamente. Cada um deve decidir, **sem se comunicar com o outro**, se vai **Calar** ou **Confessar**.

A decisão de cada um afeta diretamente a pena dos dois.

---

## 📋 Regras

| Jogador A \ Jogador B | 🤐 Cala | 🗣️ Confessa |
|---|---|---|
| 🤐 **Cala**     | A: 1 ano  / B: 1 ano  | A: 10 anos / B: **Livre** |
| 🗣️ **Confessa** | A: **Livre** / B: 10 anos | A: 5 anos / B: 5 anos |

- Se **ambos calarem** → cada um pega **1 ano** de prisão.
- Se **ambos confessarem** → cada um pega **5 anos** de prisão.
- Se **um confessar e o outro calar** → quem confessou **fica livre** e quem calou pega **10 anos**.

---

## 🎮 Como jogar

1. O **administrador** cria uma partida no painel Admin.
2. O Admin compartilha os links de **P1** e **P2** com cada jogador.
3. Cada jogador acessa seu link e escolhe **Calar** ou **Confessar** — sem saber a escolha do outro.
4. Quando os dois jogarem, o resultado é revelado automaticamente.
5. O **Acompanhar Partida** permite ver o resultado em tempo real.

---

## 🖥️ Aplicativos da plataforma

| App | Porta | Descrição |
|---|---|---|
| **Admin** | 3000 | Gerencia partidas, jogadores e resultados |
| **Jogador** | 3001 | Interface para o jogador fazer sua escolha |
| **Acompanhar** | 3003 | Acompanha a partida em tempo real |
| **Backend** | 8080 | API REST + WebSocket |

---

## 🚀 Como rodar

```bash
docker compose -f infra/docker-compose.yml up -d
```

---

## 🧠 Por que é um dilema?

A escolha **racional individual** (confessar) leva ao pior resultado **coletivo** (5+5 anos).  
A escolha **cooperativa** (calar) gera o melhor resultado coletivo (1+1 ano).  
Esse paradoxo é estudado em economia, política, biologia e ciências sociais.
