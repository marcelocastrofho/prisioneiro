FROM node:14

# Define o diretório de trabalho
WORKDIR /usr/src/app

# Copia os arquivos de configuração do package.json e package-lock.json
COPY package*.json ./

# Instala as dependências do projeto
RUN npm install

# Copia o restante do código-fonte para o contêiner
COPY ./src ./src

# Expõe a porta que o servidor irá escutar
EXPOSE 3000

# Comando para iniciar a aplicação
CMD ["node", "src/app.ts"]