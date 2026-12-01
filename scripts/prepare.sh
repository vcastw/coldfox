#!/usr/bin/env bash
# Aplica branding, configuração, patches e mozconfig do ColdFox sobre a árvore de fontes.
# shellcheck source=scripts/common.sh
source "$(dirname "$0")/common.sh"
need patch

[ -f "$SRC_DIR/.coldfox-version" ] || die "fonte não encontrada em $SRC_DIR (rode scripts/fetch.sh)"
[ ! -f "$SRC_DIR/.coldfox-prepared" ] || die "fonte já preparada; rode scripts/fetch.sh para recomeçar de uma árvore limpa"

# Remove comentários e linhas vazias: os arquivos de prefs do Firefox passam por um
# pré-processador, e assim só entram neles linhas pref(...) simples.
prefs_block() {
  echo
  echo "// ---- ColdFox (gerado de settings/coldfox.js) ----"
  grep -E '^pref\(' "$ROOT/settings/coldfox.js"
}

apply_patches() {
  local dir="$1" p
  shopt -s nullglob
  for p in "$dir"/*.patch; do
    log "  $(basename "$p")"
    patch -d "$SRC_DIR" -p1 --forward --no-backup-if-mismatch < "$p" || die "falha ao aplicar $(basename "$p")"
  done
}

if [ "$TARGET" = android ]; then
  "$ROOT/scripts/prepare-android.sh"
  log "Prefs (GeckoView)"
  prefs_block >> "$SRC_DIR/mobile/android/app/geckoview-prefs.js"
  log "Patches"
  apply_patches "$ROOT/patches/android"
else
  log "Branding"
  # Base: o branding "unofficial" do próprio Firefox (ícones genéricos, sem marcas registradas).
  rm -rf "$SRC_DIR/browser/branding/coldfox"
  cp -r "$SRC_DIR/browser/branding/unofficial" "$SRC_DIR/browser/branding/coldfox"
  cp -r "$ROOT/branding/." "$SRC_DIR/browser/branding/coldfox/"

  log "Prefs e políticas"
  prefs_block >> "$SRC_DIR/browser/app/profile/firefox.js"
  # Versão do release (tag vX.Y), para o aviso de versão nova (ui/atualizacoes) saber se
  # há uma mais nova. Compilação de teste fica sem ela e não consulta o GitHub.
  if [ -n "${COLDFOX_VERSION:-}" ]; then
    [[ "$COLDFOX_VERSION" =~ ^v[0-9]+(\.[0-9]+){1,2}$ ]] || die "COLDFOX_VERSION inválida: $COLDFOX_VERSION"
    echo "pref(\"coldfox.version\", \"$COLDFOX_VERSION\");" >> "$SRC_DIR/browser/app/profile/firefox.js"
  fi
  # Na compilação, a primeira abertura mostra a página Primeiros passos (ui/, patches/0005);
  # settings/policies.json deixa em branco para quem usa só a configuração num Firefox oficial.
  python3 - "$ROOT/settings/policies.json" "$SRC_DIR/browser/app/distribution/policies.json" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
d["policies"]["OverrideFirstRunPage"] = "chrome://browser/content/coldfox/primeiros-passos.html"
open(sys.argv[2], "w").write(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
PY

  log "Interface (ui/)"
  # Arquivos novos copiados aqui; os patches 0004, 0005 e 0006 só os registram.
  # Os dois CSS vão no fim de arquivos do Firefox: se um deles sumir numa versão nova, para.
  sidebar_css="$SRC_DIR/browser/components/sidebar/sidebar-main.css"
  in_content_css="$SRC_DIR/toolkit/themes/shared/in-content/common-shared.css"
  for f in "$sidebar_css" "$in_content_css"; do
    [ -f "$f" ] || die "não encontrado: ${f#"$SRC_DIR"/} (o Firefox mudou; atualize scripts/prepare.sh)"
  done
  mkdir -p "$SRC_DIR/browser/themes/addons/coldfox" "$SRC_DIR/browser/base/content/coldfox"
  cp "$ROOT/ui/atualizacoes/ColdFoxAtualizacoes.sys.mjs" "$SRC_DIR/browser/modules/"
  cp "$ROOT"/ui/tema/* "$SRC_DIR/browser/themes/addons/coldfox/"
  cp "$ROOT"/ui/primeiros-passos/* "$SRC_DIR/browser/base/content/coldfox/"
  { echo; echo "/* ---- ColdFox (gerado de ui/barra-lateral.css) ---- */"; cat "$ROOT/ui/barra-lateral.css"; } >> "$sidebar_css"
  { echo; echo "/* ---- ColdFox (gerado de ui/paginas-internas.css) ---- */"; cat "$ROOT/ui/paginas-internas.css"; } >> "$in_content_css"

  log "Patches"
  apply_patches "$ROOT/patches"
fi

log "mozconfig"
cp "$ROOT/mozconfig" "$SRC_DIR/mozconfig"
touch "$SRC_DIR/.coldfox-prepared"
