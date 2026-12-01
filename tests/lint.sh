#!/usr/bin/env bash
# Verificações estáticas rápidas (rodam no CI a cada push).
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== policies.json é JSON válido"
jq -e '.policies | type == "object"' settings/policies.json >/dev/null

echo "== policies.json: buscadores e credenciais"
# Buscador padrão precisa existir (senão o Firefox ignora o Default em silêncio);
# todo buscador adicionado vai por HTTPS; senhas e cartões ficam desligados.
jq -e '.policies.SearchEngines as $s
  | ([$s.Add[].Name] + ["DuckDuckGo"] | index($s.Default)) != null
  and all($s.Add[]; .URLTemplate | startswith("https://") and contains("{searchTerms}"))' \
  settings/policies.json >/dev/null || { echo "SearchEngines inválido"; exit 1; }
jq -e '.policies.PasswordManagerEnabled == false and .policies.AutofillCreditCardEnabled == false' \
  settings/policies.json >/dev/null || { echo "senhas/cartões deveriam estar desligados"; exit 1; }

echo "== coldfox.js: formato das prefs e duplicadas"
# Só comentários //, linhas vazias e pref("nome", literal[, locked]); — é o que o
# pré-processador de prefs do Firefox aceita sem surpresas.
bad="$(grep -vE '^(//.*)?$' settings/coldfox.js \
  | grep -vE "^pref\\(\"[A-Za-z0-9_.-]+\", (\"[^\"]*\"|'[^']*'|true|false|-?[0-9]+)(, locked)?\\);\$" || true)"
[ -z "$bad" ] || { echo "linhas fora do formato:"; echo "$bad"; exit 1; }
dups="$(grep -oE '^pref\("[^"]+"' settings/coldfox.js | cut -d'"' -f2 | sort | uniq -d)"
[ -z "$dups" ] || { echo "prefs duplicadas:"; echo "$dups"; exit 1; }

echo "== coldfox.js: primeira abertura fica com as políticas"
# mstone = "ignore" ou welcome_url fixo escondem a página Primeiros passos (patches/0005).
if grep -qE '^pref\("(browser\.startup\.homepage_override\.mstone|startup\.homepage_welcome_url)",' settings/coldfox.js; then
  echo "use OverrideFirstRunPage/OverridePostUpdatePage em policies.json"; exit 1
fi

echo "== patches: cabeçalhos de diff presentes"
for p in patches/*.patch patches/android/*.patch; do
  [ -e "$p" ] || continue
  if ! grep -q '^--- a/' "$p" || ! grep -q '^+++ b/' "$p"; then echo "patch malformado: $p"; exit 1; fi
done

echo "== workflows: toda action fixada por SHA (tag é mutável)"
bad="$(grep -hnE '^\s*-?\s*uses:' .github/workflows/*.yml | grep -vE 'uses: [^@]+@[0-9a-f]{40}( |$)' || true)"
[ -z "$bad" ] || { echo "actions sem SHA fixo:"; echo "$bad"; exit 1; }

echo "== keys/: chave da Mozilla bate com a impressão digital fixada em fetch.sh"
fpr="$(sed -nE 's/^MOZILLA_KEY_FPR="([0-9A-F]{40})"$/\1/p' scripts/fetch.sh)"
[ -n "$fpr" ] || { echo "MOZILLA_KEY_FPR ausente em scripts/fetch.sh"; exit 1; }
gpg --batch --with-colons --import-options show-only --import keys/mozilla-release-key.asc 2>/dev/null \
  | awk -F: '/^pub/{p=1;next} p&&/^fpr/{print $10; exit}' | grep -qx "$fpr" \
  || { echo "keys/mozilla-release-key.asc não é a chave $fpr"; exit 1; }

echo "== allowed-hosts.txt: todo host tem motivo"
bad="$(grep -vE '^(#.*)?$' tests/allowed-hosts.txt | grep -vE '^[a-z0-9.-]+  [^ ].+$' || true)"
[ -z "$bad" ] || { echo "linhas sem motivo:"; echo "$bad"; exit 1; }

echo "== branding: telas secundárias com a marca do ColdFox"
# O branding "unofficial" do Firefox, usado de base, mostra "Nightly" e um globo na janela
# "Sobre", na nova aba, no instalador e nos ícones de documento e de navegação privativa.
for f in content/about-logo.png content/about-logo@2x.png content/about-logo.svg \
         content/about-logo-private.png content/about-logo-private@2x.png content/about.png \
         content/about-wordmark.svg content/firefox-wordmark.svg content/aboutDialog.css \
         VisualElements_70.png VisualElements_150.png PrivateBrowsing_70.png PrivateBrowsing_150.png \
         pbmode.ico document.ico document.icns wizHeader.bmp wizHeaderRTL.bmp wizWatermark.bmp; do
  [ -f "branding/$f" ] || { echo "falta branding/$f (rode tools/gen-branding.py)"; exit 1; }
done
grep -q '<title>ColdFox</title>' branding/content/about-wordmark.svg branding/content/firefox-wordmark.svg \
  || { echo "wordmarks sem o texto ColdFox"; exit 1; }
# Logo do canvas de design: about-logo.svg e o ícone adaptativo do Android saem do logo.png
# (o logo antigo, vetorial, não pode sobrar em nenhum lugar).
if [ ! -f branding/logo.png ] || [ -e branding/logo.svg ]; then
  echo "branding/logo.png é o logo (sem logo.svg)"; exit 1
fi
if ! grep -q 'data:image/png;base64,' branding/content/about-logo.svg \
  || ! grep -q '@drawable/ic_coldfox_foreground' branding/android/res/drawable/ic_launcher_foreground.xml \
  || [ ! -f branding/android/res/drawable-nodpi/ic_coldfox_foreground.webp ]; then
  echo "branding desatualizado: rode tools/gen-branding.py"; exit 1
fi

echo "== ui/: tema ColdFox e Primeiros passos"
# Chave de cor desconhecida é ignorada em silêncio pelo Firefox; JSON quebrado derruba o tema;
# arquivo não registrado no jar.mn não entra no navegador.
python3 - <<'PY'
import json, re, sys
from pathlib import Path
m = json.loads(Path("ui/tema/manifest.json").read_text())
ok = set("""bookmark_text button_background_active button_background_hover icons icons_attention
frame frame_inactive ntp_background ntp_card_background ntp_text popup popup_border
popup_highlight popup_highlight_text popup_text sidebar sidebar_border sidebar_highlight
sidebar_highlight_text sidebar_text tab_background_separator tab_background_text tab_line
tab_loading tab_selected tab_text toolbar toolbar_bottom_separator toolbar_field
toolbar_field_border toolbar_field_border_focus toolbar_field_focus toolbar_field_highlight
toolbar_field_highlight_text toolbar_field_separator toolbar_field_text toolbar_field_text_focus
toolbar_text toolbar_top_separator toolbar_vertical_separator""".split())
ok |= set(m.get("theme_experiment", {}).get("colors", {}))
# Tema claro em "theme" e escuro em "dark_theme" (o Firefox segue o sistema), com as
# mesmas cores definidas nos dois.
escuro = m.get("dark_theme", {}).get("colors", {})
erros = [f"cor desconhecida: {k}" for k in sorted((set(m["theme"]["colors"]) | set(escuro)) - ok)]
if not escuro:
    erros.append("ui/tema sem dark_theme: falta a versão clara ou a escura")
elif set(escuro) != set(m["theme"]["colors"]):
    erros.append(f"claro e escuro com cores diferentes: {sorted(set(escuro) ^ set(m['theme']['colors']))}")
tid = m["browser_specific_settings"]["gecko"]["id"]
p4 = Path("patches/0004-tema-coldfox.patch").read_text()
p5 = Path("patches/0005-primeiros-passos.patch").read_text()
if f'"{tid}",' not in p4:
    erros.append(f"id {tid} não registrado em BuiltInThemeConfig (patches/0004)")
# Só a pref padrão não ativa: num perfil novo o XPIProvider liga o default-theme.
if f'kColdFoxThemeID = "{tid}"' not in p4 or "addon.enable()" not in p4:
    erros.append(f"tema {tid} não é ativado no primeiro início (BuiltInThemes, patches/0004)")
for f in sorted(Path("ui/tema").iterdir()):
    if f"(coldfox/{f.name})" not in p4:
        erros.append(f"ui/tema/{f.name} fora do jar.mn (patches/0004)")
for f in sorted(Path("ui/primeiros-passos").iterdir()):
    if f"(content/coldfox/{f.name})" not in p5:
        erros.append(f"ui/primeiros-passos/{f.name} fora do jar.mn (patches/0005)")
# Aviso de versão nova (ui/atualizacoes, patches/0006): registrado, copiado, ligado de
# fábrica sem trava, link fixo (nunca o html_url da resposta) e host declarado.
p6 = Path("patches/0006-aviso-de-versao-nova.patch").read_text()
for f in sorted(Path("ui/atualizacoes").glob("*.sys.mjs")):
    nome = f.stem.split(".")[0]
    if f'+    "{f.name}",' not in p6 or f"resource:///modules/{f.name} {nome}.init" not in p6:
        erros.append(f"ui/atualizacoes/{f.name} não registrado em patches/0006")
    if f"ui/atualizacoes/{f.name}" not in Path("scripts/prepare.sh").read_text():
        erros.append(f"ui/atualizacoes/{f.name} não é copiado por scripts/prepare.sh")
    src = f.read_text()
    if "html_url" in src or 'const PAGINA = "https://github.com/vcastw/coldfox/releases/latest";' not in src:
        erros.append(f"{f.name}: o link aberto deve ser fixo, não vir da resposta do GitHub")
if 'pref("coldfox.update.notify", true);' not in Path("settings/coldfox.js").read_text():
    erros.append("coldfox.update.notify deve vir ligado e sem trava (a pessoa pode desligar)")
if not any(l.split()[:1] == ["api.github.com"] for l in Path("tests/allowed-hosts.txt").read_text().splitlines()):
    erros.append("api.github.com (aviso de versão nova) fora de tests/allowed-hosts.txt")
css = m.get("theme_experiment", {}).get("stylesheet")
if not css or not Path("ui/tema", css).is_file():
    erros.append("theme_experiment.stylesheet ausente")
if erros:
    sys.exit("\n".join(erros))
PY

echo "== mozconfig: sintaxe shell"
bash -n mozconfig

echo "== shellcheck"
shellcheck -x scripts/*.sh tests/*.sh tools/*.sh

echo "== Python dos testes: sintaxe"
python3 -m py_compile tests/*.py tools/*.py

echo "== Release: só artefatos finais"
# O APK antes da assinatura tem os mesmos nomes de arquivo do assinado; não pode casar com
# o padrão que o job de release baixa.
grep -q 'pattern: coldfox-\*' .github/workflows/build.yml \
  || { echo "ERRO: o job de release precisa baixar só pattern: coldfox-*"; exit 1; }
if grep -nE 'name: coldfox-.*unsigned' .github/workflows/build.yml; then
  echo "ERRO: artefato não assinado com nome que casa com coldfox-*"; exit 1
fi

# Android: o Fenix com duas JVMs de 7 GB estoura a memória do runner ("lost communication").
if ! grep -q 'gradle --stop' scripts/build.sh \
  || ! grep -q 'max-workers=2 -Pkotlin.compiler.execution.strategy=in-process fenix:assembleRelease' scripts/build.sh; then
  echo "ERRO: o build do Fenix precisa parar o daemon e rodar com --max-workers=2 e Kotlin in-process"; exit 1
fi

# Release sem a chave do Android não sai (falha fechado), e o job de release depende disso.
grep -q 'needs: \[release-check, ' .github/workflows/build.yml \
  || { echo "ERRO: o job de release precisa depender de release-check"; exit 1; }
grep -q "Android Debug" .github/workflows/build.yml \
  || { echo "ERRO: android-sign precisa reprovar chave de debug em release"; exit 1; }

# Entradas do disparo manual só por variável de ambiente, nunca dentro de um `run:`
# (texto interpolado no shell vira injeção de comando).
python3 - <<'PY'
import glob, sys, yaml
ruim = [f"{f}: job {j}: {st.get('name', st['run'][:40])}"
        for f in glob.glob(".github/workflows/*.yml")
        for j, job in yaml.safe_load(open(f))["jobs"].items()
        for st in job.get("steps", [])
        if "${{" in st.get("run", "") and ("inputs." in st["run"] or "github.event." in st["run"] or "github.ref_name" in st["run"])]
if ruim:
    sys.exit("ERRO: expressão controlável por quem dispara dentro de run: (use env:)\n" + "\n".join(ruim))
PY

echo "== Empacotamento, release e instalador (pacotes falsos)"
tests/test-package.sh
tests/test-release.sh

echo "OK"
