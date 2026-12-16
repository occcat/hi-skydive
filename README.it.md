<div align="center">

<img src="docs/assets/banner.svg" alt="Hi Skydive" width="100%">

**Di’ «Hi Skydive» per parlare con Skydive sul Mac senza usare Siri.**

<p>
  <a href="https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg"><img src="https://img.shields.io/badge/Scarica%20per%20macOS-v1.0.0%20DMG-1266BC?style=for-the-badge&amp;logo=apple&amp;logoColor=white&amp;labelColor=101722" alt="Scarica per macOS · v1.0.0 DMG"></a>
</p>

<p><a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.pt.md">Português</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <b>Italiano</b> · <a href="README.ru.md">Русский</a></p>

<p><a href="#install">Installazione</a> · <a href="#first-use">Primi passi</a> · <a href="docs/setup.md">Risoluzione dei problemi</a> · <a href="docs/testing.md">Test</a> · <a href="LICENSE">Licenza MIT</a></p>

</div>

Hi Skydive è un’app indipendente per la barra dei menu che funziona con [Skydive in ChatGPT per Mac](https://openai.com/index/meet-skydive/). Riconosce la frase sul Mac, libera il microfono e chiede a Skydive di avviare l’input vocale.

## Funzioni

- **Riconoscimento locale.** Usa il modello di dettatura in inglese americano di macOS. Non salva registrazioni né trascrizioni.
- **Accesso diretto alla voce.** Preferisce **Session → Start Voice** perché la scorciatoia abituale può riaprire un campo di testo.
- **Rispetto della sessione.** Attende che la conversazione finisca e non riattiva un microfono disattivato.
- **Barra dei menu e Dock.** Controlla lo stato, sospendi o riprendi l’ascolto oppure esci dall’app. L’avvio al login è facoltativo.

<a id="install"></a>

## Installazione

**Hi Skydive supporta solo macOS. Windows non è supportato.**

**[Scarica il DMG](https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg)** · [v1.0.0](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0) · Apple Silicon + Intel

Apri l’immagine disco, trascina **Hi Skydive** in **Applicazioni** e avvialo da lì. Il programma di installazione Universal 2 è firmato con Developer ID e autenticato da Apple. Non servono Xcode o un account sviluppatore.

Occorrono macOS 26 o successivo, il modello di dettatura **en_US** installato e [Skydive in ChatGPT per Mac](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac). Apri Skydive una volta e lascialo in background.

[Note di rilascio e checksum](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0)

### Compilare dai sorgenti

Servono Swift 6.2 o successivo e l’SDK di macOS 26 o successivo.

```sh
git clone https://github.com/occcat/hi-skydive.git
cd hi-skydive
./build --local
open "Hi Skydive.app"
```

I comandi creano un’app firmata localmente nella cartella del progetto. Non servono un account sviluppatore, una chiave API o un file `.env`.

<a id="first-use"></a>

## Primi passi

Se hai compilato l’app, apri **使用引导…** nella barra dei menu. Autorizza **麦克风** (microfono) e **辅助功能** (accessibilità). Scegli **试试口令** per fare una prova sul Mac o **开始使用** per terminare. Puoi rivedere i permessi in **权限设置**. Se hai scaricato la versione 1.0.0, segui i passaggi 1 e 2.

1. Fai clic sul microfono nella barra dei menu. L’interfaccia è in cinese semplificato. Seleziona **允许辅助功能…** e autorizza Hi Skydive in Impostazioni di Sistema → Privacy e sicurezza → Accessibilità.
2. Nello stesso menu scegli **允许麦克风…** e autorizza il microfono.
3. Quando l’icona del microfono diventa piena, pronuncia solo **Hi Skydive**. Attendi **Talk or type** prima di fare la richiesta. L’audio durante il passaggio non viene inoltrato.
4. Usa **暂停监听** per sospendere l’ascolto e **恢复监听** per riprenderlo. **退出 Hi Skydive** chiude l’assistente senza interrompere la conversazione in Skydive.

## Verifica

Sospendi l’app prima delle prove in Terminale. Terminale potrebbe richiedere autorizzazioni separate.

```sh
./run --check
./run --dry-run
```

Il primo comando controlla autorizzazioni, modello e stato. Il secondo si chiude dopo aver riconosciuto la frase. `./run --wake` avvia una vera sessione vocale. Usa `swift test` e `./test` per i test unitari e le prove con voce sintetica.

## Privacy e limiti

Durante l’ascolto il Mac elabora l’audio in locale. Altre voci e registrazioni possono attivare l’app, che non verifica l’identità di chi parla. La conversazione successiva dipende dai servizi e dalle autorizzazioni di Skydive. L’integrazione usa i controlli in inglese. Se la voce non si attiva entro circa dieci secondi, cerca **Speak to Skydive**.

[Configurazione e avvio automatico](docs/setup.md) · [Sviluppo](docs/development.md) · [Test](docs/testing.md)

## Contributi

Non accettiamo pull request esterne. Se hai un’idea, puoi [creare un fork di questo repository](https://github.com/occcat/hi-skydive/fork) e svilupparla nella tua versione.
