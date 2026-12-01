/* ColdFox: ações da página Primeiros passos. Nada muda sem um clique da pessoa. */
"use strict";

const { MigrationUtils } = ChromeUtils.importESModule(
  "resource:///modules/MigrationUtils.sys.mjs"
);
const { SearchService } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/search/SearchService.sys.mjs"
);

function chromeWindow() {
  return window.browsingContext.topChromeWindow;
}

async function marcarBuscaAtual() {
  await SearchService.init();
  const atual = (await SearchService.getDefault()).name;
  for (const input of document.querySelectorAll('input[name="busca"]')) {
    const engine = SearchService.getEngineByName(input.value);
    input.closest("label").hidden = !engine;
    input.checked = input.value === atual;
  }
}

function marcarProtecao() {
  const atual = Services.prefs.getStringPref("browser.contentblocking.category", "standard");
  for (const input of document.querySelectorAll('input[name="protecao"]')) {
    input.checked = input.value === atual;
  }
}

window.addEventListener("DOMContentLoaded", () => {
  marcarProtecao();
  marcarBuscaAtual().catch(console.error);

  // Aviso de versão nova (ui/atualizacoes): ligado de fábrica, a pessoa pode desligar.
  const aviso = document.getElementById("aviso-versao");
  aviso.checked = Services.prefs.getBoolPref("coldfox.update.notify", true);
  aviso.addEventListener("change", () => {
    Services.prefs.setBoolPref("coldfox.update.notify", aviso.checked);
  });

  document.getElementById("importar").addEventListener("click", () => {
    MigrationUtils.showMigrationWizard(chromeWindow(), {
      entrypoint: MigrationUtils.MIGRATION_ENTRYPOINTS.UNKNOWN,
    });
  });

  document.getElementById("padrao").addEventListener("click", () => {
    const status = document.getElementById("padrao-status");
    try {
      Cc["@mozilla.org/browser/shell-service;1"]
        .getService(Ci.nsIShellService)
        .setDefaultBrowser(false);
      status.textContent = "Pronto. Confirme no sistema, se ele pedir.";
    } catch (e) {
      console.error(e);
      status.textContent = "O sistema não deixou mudar daqui. Use as configurações do sistema.";
    }
  });

  for (const input of document.querySelectorAll('input[name="protecao"]')) {
    input.addEventListener("change", () => {
      Services.prefs.setStringPref("browser.contentblocking.category", input.value);
    });
  }

  for (const input of document.querySelectorAll('input[name="busca"]')) {
    input.addEventListener("change", async () => {
      const engine = SearchService.getEngineByName(input.value);
      if (engine) {
        await SearchService.setDefault(engine, SearchService.CHANGE_REASON.USER);
      }
    });
  }
});
