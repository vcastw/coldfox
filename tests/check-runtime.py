#!/usr/bin/env python3
"""Teste de runtime: sobe um Firefox/ColdFox real (headless) que já tenha a
configuração aplicada e confere, via Marionette, que:

  * toda pref de settings/coldfox.js tem o valor esperado (e está travada, se `locked`);
  * as políticas de policies.json estão ativas e foram aceitas sem erro;
  * os buscadores visíveis são exatamente os de SearchEngines.Add + DuckDuckGo, com o
    padrão de SearchEngines.Default (só três opções, sem Google, Bing etc.).

Uso: tests/check-runtime.py /caminho/para/firefox   (o executável)
"""
import json
import re
import socket
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PORT = 2828

PREF_RE = re.compile(r'^pref\("([^"]+)", (.+?)(, locked)?\);$')


def expected_prefs():
    prefs = []
    for line in (ROOT / "settings/coldfox.js").read_text().splitlines():
        m = PREF_RE.match(line)
        if m:
            raw = m[2]
            value = raw[1:-1] if raw.startswith("'") else json.loads(raw)  # '...' guarda JSON
            prefs.append({"name": m[1], "value": value, "locked": bool(m[3])})
    return prefs


def temp_profile():
    # No Windows o navegador pode ainda segurar arquivos do perfil por um instante.
    return tempfile.TemporaryDirectory(ignore_cleanup_errors=True)


def start(binary, profile, *extra):
    args = [binary, "--headless", "--no-remote", *extra, "--profile", profile]
    if sys.platform == "win32":
        # O .exe do Windows é um lançador que abre o navegador em outro processo;
        # com isto ele fica vivo até o navegador sair e stop() alcança os dois.
        args.insert(1, "-wait-for-browser")
    return subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def stop(proc):
    if sys.platform == "win32":
        subprocess.run(["taskkill", "/F", "/T", "/PID", str(proc.pid)], capture_output=True)
    else:
        proc.terminate()
    try:
        proc.wait(timeout=20)
    except subprocess.TimeoutExpired:
        proc.kill()


class Marionette:
    def __init__(self, port, timeout=90):
        deadline = time.time() + timeout
        while True:
            try:
                self.sock = socket.create_connection(("127.0.0.1", port), timeout=30)
                break
            except OSError:
                if time.time() > deadline:
                    raise
                time.sleep(0.5)
        # Os scripts assíncronos esperam até 60 s (busca + tema); a leitura precisa esperar
        # mais que isso, senão o erro real some atrás de um TimeoutError do socket.
        self.sock.settimeout(150)
        self.buf = b""
        self.msg_id = 0
        self._recv()  # handshake

    def _recv(self):
        while b":" not in self.buf:
            self.buf += self._read()
        length, _, rest = self.buf.partition(b":")
        length = int(length)
        while len(rest) < length:
            rest += self._read()
        self.buf = rest[length:]
        return json.loads(rest[:length])

    def _read(self):
        chunk = self.sock.recv(65536)
        if not chunk:
            raise ConnectionError("Marionette fechou a conexão")
        return chunk

    def send(self, command, params=None):
        self.msg_id += 1
        payload = json.dumps([0, self.msg_id, command, params or {}]).encode()
        self.sock.sendall(str(len(payload)).encode() + b":" + payload)
        _type, _id, error, result = self._recv()
        if error:
            raise RuntimeError(f"{command}: {error}")
        return result


CHROME_SCRIPT = """
const [prefs] = arguments;
const P = Services.prefs;
const read = name => {
  switch (P.getPrefType(name)) {
    case P.PREF_BOOL: return P.getBoolPref(name);
    case P.PREF_INT: return P.getIntPref(name);
    case P.PREF_STRING: return P.getStringPref(name);
    default: return null;
  }
};
return {
  prefs: prefs.map(p => ({name: p.name, value: read(p.name), locked: P.prefIsLocked(p.name)})),
  policyStatus: Services.policies.status,
  policyActive: Services.policies.ACTIVE,
  activePolicies: Object.keys(Services.policies.getActivePolicies() || {}),
  app: Services.appinfo.name + " " + Services.appinfo.version,
};
"""

# A política SearchEngines é aplicada depois que o serviço de busca inicia: espera até 30 s.
SEARCH_SCRIPT = """
const done = arguments[arguments.length - 1];
const [expectedDefault, THEME_ID] = arguments;
// Firefox 140+: o serviço de busca é o módulo SearchService (Services.search saiu).
const {SearchService} = ChromeUtils.importESModule("moz-src:///toolkit/components/search/SearchService.sys.mjs");
(async () => {
  await SearchService.init();
  let names = [], def = null;
  for (let i = 0; i < 60; i++) {
    names = (await SearchService.getVisibleEngines()).map(e => e.name);
    def = (await SearchService.getDefault()).name;
    if (def === expectedDefault) break;
    await new Promise(r => setTimeout(r, 500));
  }
  const {AddonManager} = ChromeUtils.importESModule("resource://gre/modules/AddonManager.sys.mjs");
  let theme = null;
  // No Firefox oficial (testado no CI com a configuração do ColdFox) o tema não existe.
  const coldfox = Services.appinfo.vendor === "ColdFox";
  for (let i = 0; coldfox && i < 60 && !theme?.isActive; i++) {
    theme = await AddonManager.getAddonByID(THEME_ID);
    if (!theme?.isActive) await new Promise(r => setTimeout(r, 500));
  }
  // Página de primeira abertura (ui/primeiros-passos, patches/0005), registrada no jar.mn.
  let welcome = null;
  if (coldfox) {
    welcome = await fetch("chrome://browser/content/coldfox/primeiros-passos.html")
      .then(r => r.ok, () => false);
  }
  const welcomeUrl = Services.prefs.getStringPref("startup.homepage_welcome_url", "");
  // Aviso de versão nova (ui/atualizacoes, patches/0006): módulo presente e comparação certa.
  let update = null;
  if (coldfox) {
    try {
      const {ColdFoxAtualizacoes: A} = ChromeUtils.importESModule("resource:///modules/ColdFoxAtualizacoes.sys.mjs");
      update = [A.maisNova("v0.3", "v0.2"), A.maisNova("v0.10", "v0.9"), A.maisNova("v0.2", "v0.2"),
                A.maisNova("v0.1", "v0.2"), A.maisNova("v1<x>", "v0.2")].join();
    } catch (e) {
      update = String(e);
    }
  }
  done({names, def, vendor: Services.appinfo.vendor, themeActive: !!theme?.isActive, welcome, welcomeUrl, update});
})().catch(e => done({error: String(e)}));
"""

THEME_ID = "coldfox-dark@coldfox.browser"  # patches/0004-tema-coldfox.patch

# Além dos adicionados pela política, só este buscador embutido do Firefox fica.
BUILTIN_SEARCH = {"DuckDuckGo"}


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    binary = sys.argv[1]
    prefs = expected_prefs()
    policies = json.loads((ROOT / "settings/policies.json").read_text())["policies"]

    with temp_profile() as profile:
        # Sem isto o Marionette aplica suas próprias prefs "recomendadas" para automação
        # (que desligam telemetria, safebrowsing etc.) e mascararia o resultado.
        Path(profile, "user.js").write_text('user_pref("remote.prefs.recommended", false);\n')
        proc = start(binary, profile, "--marionette", "-remote-allow-system-access")
        try:
            m = Marionette(PORT)
            m.send("WebDriver:NewSession", {})
            m.send("Marionette:SetContext", {"value": "chrome"})
            got = m.send("WebDriver:ExecuteScript", {"script": CHROME_SCRIPT, "args": [prefs]})["value"]
            engines = policies["SearchEngines"]
            # Busca (até 30 s) + tema (até 30 s) + folga.
            m.send("WebDriver:SetTimeouts", {"script": 90000})
            search = m.send("WebDriver:ExecuteAsyncScript", {
                "script": SEARCH_SCRIPT, "args": [engines["Default"], THEME_ID],
            })["value"]
        finally:
            stop(proc)

    failures = []
    actual = {p["name"]: p for p in got["prefs"]}
    for p in prefs:
        a = actual[p["name"]]
        if a["value"] != p["value"]:
            failures.append(f'pref {p["name"]}: esperado {p["value"]!r}, obtido {a["value"]!r}')
        if p["locked"] and not a["locked"]:
            failures.append(f'pref {p["name"]}: deveria estar travada')

    if got["policyStatus"] != got["policyActive"]:
        failures.append("políticas não estão ativas (policies.json não foi carregado)")
    missing = sorted(set(policies) - set(got["activePolicies"]))
    if missing:
        failures.append(f"políticas rejeitadas/ignoradas: {', '.join(missing)}")

    if "error" in search:
        failures.append(f'serviço de busca: {search["error"]}')
    else:
        want = {e["Name"] for e in engines["Add"]} | BUILTIN_SEARCH
        if set(search["names"]) != want:
            failures.append(f'buscadores: esperado {sorted(want)}, obtido {sorted(search["names"])}')
        if search["vendor"] == "ColdFox" and not search["themeActive"]:
            failures.append(f"tema {THEME_ID} não está ativo")
        if search["vendor"] == "ColdFox" and not search["welcome"]:
            failures.append("página Primeiros passos ausente")
        if search["vendor"] == "ColdFox" and "primeiros-passos" not in search["welcomeUrl"]:
            failures.append(f'primeira abertura não abre Primeiros passos: {search["welcomeUrl"]!r}')
        if search["vendor"] == "ColdFox" and search["update"] != "true,true,false,false,false":
            failures.append(f'aviso de versão nova: {search["update"]!r}')
        if search["def"] != engines["Default"]:
            failures.append(f'buscador padrão: esperado {engines["Default"]!r}, obtido {search["def"]!r}')

    print(f'{got["app"]}: {len(prefs)} prefs e {len(policies)} políticas conferidas')
    if failures:
        print("\n".join("FALHA: " + f for f in failures))
        sys.exit(1)
    print("OK")


if __name__ == "__main__":
    main()
