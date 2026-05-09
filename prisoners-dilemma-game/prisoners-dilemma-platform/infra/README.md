# Infraestrutura do Projeto Prisoner's Dilemma

Este diretório contém a documentação relacionada à infraestrutura do projeto "Prisoner's Dilemma". Abaixo estão os principais componentes e suas descrições:

## Estrutura do Projeto

- **docker-compose.yml**: Este arquivo orquestra os serviços necessários para o funcionamento do projeto, incluindo o backend e os aplicativos Flutter. Ele define como os contêineres devem ser construídos e interagir entre si.

## Como Usar

1. **Pré-requisitos**: Certifique-se de ter o Docker e o Docker Compose instalados em sua máquina.
2. **Construir e Iniciar os Contêineres**:
   - Navegue até o diretório `infra`.
   - Execute o comando:
     ```
     docker-compose up --build
     ```
   - Isso irá construir as imagens e iniciar os serviços definidos no `docker-compose.yml`.

3. **Acessar os Aplicativos**:
   - O aplicativo do jogador pode ser acessado em `http://localhost:3000`.
   - O console de administração pode ser acessado em `http://localhost:3001`.

## Contribuições

Contribuições são bem-vindas! Sinta-se à vontade para abrir issues ou pull requests para melhorias e correções.

## Licença

Este projeto está licenciado sob a MIT License. Veja o arquivo LICENSE para mais detalhes.