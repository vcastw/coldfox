/* ColdFox: aviso de versão nova (ui/atualizacoes, registrado por patches/0006).
 *
 * O ColdFox não tem atualizador automático. Uma vez por dia este módulo pergunta ao
 * GitHub qual é o último release e, se for mais novo que o desta compilação, mostra uma
 * barra com "Baixar" e "Não avisar mais". Ligado de fábrica; desliga pela barra, pela
 * página Primeiros passos ou pela pref coldfox.update.notify.
 *
 * Fronteira: a resposta vem da rede e não é confiável. Só se usa tag_name, e só se casar
 * com vX.Y(.Z); o link aberto é fixo, nunca um que venha na resposta. Sem cookies nem
 * referer: o GitHub vê o IP uma vez por dia, como qualquer visita à página de releases.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  setInterval: "resource://gre/modules/Timer.sys.mjs",
});

const PREF_LIGADO = "coldfox.update.notify";
// Gravada por scripts/prepare.sh só nas compilações de release (tag vX.Y).
const PREF_VERSAO = "coldfox.version";
const PREF_ULTIMA = "coldfox.update.lastCheck";
const PAGINA = "https://github.com/vcastw/coldfox/releases/latest";
const UM_DIA = 24 * 60 * 60;
const TAG = /^v(\d{1,4})\.(\d{1,4})(?:\.(\d{1,4}))?$/;

const TEXTOS = {
  pt: {
    aviso: tag => `Saiu o ColdFox ${tag}, com correções de segurança. Baixe e instale por cima da versão atual.`,
    baixar: "Baixar",
    desligar: "Não avisar mais",
  },
  en: {
    aviso: tag => `ColdFox ${tag} is out, with security fixes. Download it and install it over this version.`,
    baixar: "Download",
    desligar: "Don't remind me",
  },
};

export const ColdFoxAtualizacoes = {
  // Trocável nos testes (tests/check-runtime.py usa um data: URL).
  api: "https://api.github.com/repos/vcastw/coldfox/releases/latest",
  _intervalo: null,

  // browser-idle-startup: confere agora e de 6 em 6 horas (no máximo uma consulta por dia).
  init() {
    this.verificar();
    this._intervalo ??= lazy.setInterval(() => this.verificar(), 6 * 60 * 60 * 1000);
  },

  partes(tag) {
    const m = typeof tag === "string" ? TAG.exec(tag) : null;
    return m ? [Number(m[1]), Number(m[2]), Number(m[3] || 0)] : null;
  },

  maisNova(tag, atual) {
    const a = this.partes(tag);
    const b = this.partes(atual);
    if (!a || !b) {
      return false;
    }
    for (let i = 0; i < 3; i++) {
      if (a[i] !== b[i]) {
        return a[i] > b[i];
      }
    }
    return false;
  },

  // Devolve a tag mais nova encontrada (e mostra o aviso) ou null.
  async verificar({ forcar = false } = {}) {
    try {
      if (!Services.prefs.getBoolPref(PREF_LIGADO, true)) {
        return null;
      }
      const atual = Services.prefs.getStringPref(PREF_VERSAO, "");
      // Compilação de teste (sem tag): não há com o que comparar, e não consulta.
      if (!this.partes(atual) || Services.io.offline) {
        return null;
      }
      const agora = Math.floor(Date.now() / 1000);
      if (!forcar && agora - Services.prefs.getIntPref(PREF_ULTIMA, 0) < UM_DIA) {
        return null;
      }
      Services.prefs.setIntPref(PREF_ULTIMA, agora);
      const resposta = await fetch(this.api, {
        credentials: "omit",
        cache: "no-store",
        referrerPolicy: "no-referrer",
        headers: { Accept: "application/vnd.github+json" },
      });
      if (!resposta.ok) {
        return null;
      }
      const { tag_name: tag } = await resposta.json();
      if (!this.maisNova(tag, atual)) {
        return null;
      }
      this.avisar(tag);
      return tag;
    } catch (e) {
      // Sem rede, GitHub fora do ar ou resposta estranha: tenta de novo mais tarde.
      console.warn("ColdFox: consulta de versão nova falhou", e);
      return null;
    }
  },

  avisar(tag) {
    const win = lazy.BrowserWindowTracker.getTopWindow({ private: false });
    const caixa = win?.gNotificationBox;
    if (!caixa || caixa.getNotificationWithValue("coldfox-update")) {
      return;
    }
    const t = Services.locale.appLocaleAsBCP47.startsWith("pt") ? TEXTOS.pt : TEXTOS.en;
    caixa.appendNotification(
      "coldfox-update",
      { label: t.aviso(tag), priority: caixa.PRIORITY_INFO_HIGH },
      [
        {
          label: t.baixar,
          callback: () => {
            win.openTrustedLinkIn(PAGINA, "tab");
          },
        },
        {
          label: t.desligar,
          callback: () => {
            Services.prefs.setBoolPref(PREF_LIGADO, false);
          },
        },
      ]
    );
  },
};
