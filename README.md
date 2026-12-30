# Fazenda Feliz 3D — site oficial

Site estático do **Fazenda Feliz 3D**, versão 1.5-primavera, Safra, Alpha, da NexuStudio.
Desenvolvido por Rique Felipe.

O site publica somente a página, as imagens autorizadas e a exportação Web
já compilada. O projeto Godot, o código-fonte e o servidor multiplayer
não fazem parte deste repositório.

## Endereços

- Site: https://riquedevindie.github.io/fazenda-feliz-3d-web/
- Jogar no navegador: https://riquedevindie.github.io/fazenda-feliz-3d-web/jogar/index.html
- APK Android: https://github.com/riquedevindie/fazenda-feliz-3d-web/releases/download/safra-1.5-primavera/Fazenda-Feliz-3D-Primavera-1.5.apk
- Repositório: https://github.com/riquedevindie/fazenda-feliz-3d-web

O multiplayer continua no relay já publicado:

`wss://fazenda-feliz-relay.onrender.com/ws`

Este site não altera esse servidor.

O jogo continua em Alpha. Melhorias de desempenho e multiplayer seguem em andamento.
Os testes de três jogadores ainda estão pendentes.

## O que entra no repositório

- `index.html`, `css/`, `js/`
- imagens oficiais em `assets/`
- exportação Web em `jogar/`
- `.nojekyll`, `.gitignore`, `atualizar_site.sh`

O APK fica no GitHub Releases, não dentro do site.

A publicação anterior, Etapa 2.6, permanece recuperável no commit
`5fba37f553661f84cb5b481d9e9a136479a2ede2`, na tag `rollback-etapa-2.6`
e no Release `etapa-2.6`.

## Como atualizar o jogo Web

1. Gere a nova exportação Web na pasta de sempre. Não use este script para exportar o jogo.
2. Na pasta do site, rode:

```bash
./atualizar_site.sh "/caminho/da/nova/exportacao-web"
```

O script:

- confere `index.html`, `index.js`, `index.wasm`, `index.pck` e os arquivos auxiliares;
- copia a pasta `jogar/` anterior para `~/Área de trabalho/fazenda-feliz-site-backups/`;
- substitui somente `jogar/`;
- mantém a página inicial;
- recusa a cópia se encontrar arquivo privado.

3. Revise o site em um servidor local:

```bash
python3 -m http.server 8765
```

Abra `http://127.0.0.1:8765/` e depois `http://127.0.0.1:8765/jogar/index.html`.

4. Só então publique, com confirmação explícita:

```bash
./atualizar_site.sh publicar
```

Digite `PUBLICAR` quando o script pedir. Não há publicação automática.

## Atualizar o APK

Publique o APK novo em um Release do GitHub e atualize o link, a versão e o
tamanho na página inicial. Não coloque o APK, a assinatura nem o keystore
neste repositório.
