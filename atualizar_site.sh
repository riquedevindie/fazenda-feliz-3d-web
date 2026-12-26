#!/usr/bin/env bash
# Atualiza somente a pasta jogar/ com uma exportação Web já gerada.
# Não publica sozinho. A publicação exige o comando explícito: publicar
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")" && pwd)"
JOGAR="$RAIZ/jogar"
BACKUP_RAIZ="${FAZENDA_SITE_BACKUP:-$HOME/Área de trabalho/fazenda-feliz-site-backups}"
OBRIGATORIOS=(
  index.html
  index.js
  index.wasm
  index.pck
  index.png
  index.icon.png
  index.apple-touch-icon.png
  index.audio.worklet.js
  index.audio.position.worklet.js
)

uso() {
  cat <<'EOF'
Uso:
  ./atualizar_site.sh /caminho/da/exportacao-web
  ./atualizar_site.sh publicar

O primeiro comando valida a pasta, guarda a versão anterior fora do
repositório e substitui somente jogar/. A página inicial permanece igual.

O segundo comando mostra o estado do Git e só publica se você confirmar
digitando PUBLICAR.
EOF
}

privado() {
  local arquivo="$1"
  case "$arquivo" in
    *.gd|*.tscn|*.scn|project.godot|*.blend|*.fbx|*.apk|*.idsig|*.keystore|*.jks|*.tar|*.zip|.env|*.env)
      return 0
      ;;
  esac
  case "$arquivo" in
    *"/.godot/"*|*"/android/"*|*".atelier26"*|*Fontes-Colina.zip*)
      return 0
      ;;
  esac
  return 1
}

varrer_privados() {
  local raiz="$1"
  local achou=0
  while IFS= read -r -d '' arquivo; do
    if privado "$arquivo"; then
      echo "Arquivo privado encontrado: $arquivo" >&2
      achou=1
    fi
  done < <(find "$raiz" -type f -print0)
  return "$achou"
}

if [[ "${1:-}" == "" || "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  uso
  exit 1
fi

if [[ "$1" == "publicar" ]]; then
  cd "$RAIZ"
  if [[ ! -d .git ]]; then
    echo "Esta pasta ainda não é um repositório Git." >&2
    exit 1
  fi
  if varrer_privados "$RAIZ"; then
    :
  else
    echo "Publicação cancelada: há arquivo privado na pasta do site." >&2
    exit 1
  fi
  echo "Alterações que seriam publicadas:"
  git status --short
  echo
  git diff --stat
  echo
  read -r -p "Digite PUBLICAR para enviar ao GitHub: " conf
  if [[ "$conf" != "PUBLICAR" ]]; then
    echo "Nada foi publicado."
    exit 1
  fi
  git add -A
  if git diff --cached --quiet; then
    echo "Não há alteração nova para publicar."
    exit 0
  fi
  git commit -m "Atualiza a exportação Web do Fazenda Feliz 3D"
  git push origin main
  echo "Publicação enviada. Aguarde o GitHub Pages atualizar."
  exit 0
fi

ORIGEM="$1"
if [[ ! -d "$ORIGEM" ]]; then
  echo "A pasta de exportação não existe: $ORIGEM" >&2
  exit 1
fi

for nome in "${OBRIGATORIOS[@]}"; do
  if [[ ! -f "$ORIGEM/$nome" ]]; then
    echo "Arquivo obrigatório ausente: $ORIGEM/$nome" >&2
    exit 1
  fi
done

if varrer_privados "$ORIGEM"; then
  :
else
  echo "A pasta de exportação contém arquivo privado. Nada foi copiado." >&2
  exit 1
fi

carimbo="$(date +%Y%m%d-%H%M%S)"
destino_backup="$BACKUP_RAIZ/$carimbo"
mkdir -p "$destino_backup"
if [[ -d "$JOGAR" ]]; then
  cp -a "$JOGAR" "$destino_backup/jogar"
  echo "Cópia de segurança: $destino_backup/jogar"
fi

tmp="$RAIZ/.jogar-novo"
rm -rf "$tmp"
mkdir -p "$tmp"
# Copia somente os arquivos da exportação, preservando nomes.
cp -a "$ORIGEM"/. "$tmp"/

if varrer_privados "$tmp"; then
  :
else
  rm -rf "$tmp"
  echo "A cópia nova contém arquivo privado. A pasta jogar/ não foi alterada." >&2
  exit 1
fi

rm -rf "$JOGAR"
mv "$tmp" "$JOGAR"

echo
echo "Pasta jogar/ atualizada. A página inicial não foi alterada."
echo "Arquivos atuais em jogar/:"
find "$JOGAR" -maxdepth 1 -type f -printf '  %f\n' | sort
echo
echo "Nada foi publicado. Para publicar depois de revisar:"
echo "  ./atualizar_site.sh publicar"
