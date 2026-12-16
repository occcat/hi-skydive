<div align="center">

<img src="docs/assets/banner.svg" alt="Hi Skydive" width="100%">

**Diga “Hi Skydive” para começar a falar com o Skydive no Mac, sem usar a Siri.**

<p>
  <a href="https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg"><img src="https://img.shields.io/badge/Baixar%20para%20macOS-v1.0.0%20DMG-1266BC?style=for-the-badge&amp;logo=apple&amp;logoColor=white&amp;labelColor=101722" alt="Baixar para macOS · v1.0.0 DMG"></a>
</p>

<p><a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <b>Português</b> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a></p>

<p><a href="#install">Instalação</a> · <a href="#first-use">Primeiros passos</a> · <a href="docs/setup.md">Solução de problemas</a> · <a href="docs/testing.md">Testes</a> · <a href="LICENSE">Licença MIT</a></p>

</div>

O Hi Skydive é um aplicativo independente da barra de menus para o [Skydive no ChatGPT para Mac](https://openai.com/index/meet-skydive/). Ele reconhece a frase no Mac, libera o microfone e pede ao Skydive que inicie a entrada de voz.

## Recursos

- **Reconhecimento local.** Usa o modelo de ditado em inglês dos EUA do macOS, sem salvar áudio ou transcrições.
- **Acesso direto à voz.** Dá preferência a **Session → Start Voice**, pois o atalho comum pode reabrir o campo de texto.
- **Respeito à conversa.** Aguarda o fim da sessão e mantém o microfone silenciado se você o silenciou.
- **Barra de menus e Dock.** Consulte o estado, pause, retome ou saia. A inicialização ao iniciar sessão é opcional.

<a id="install"></a>

## Instalação

**O Hi Skydive oferece suporte apenas ao macOS. Não há suporte para Windows.**

**[Baixar o DMG](https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg)** · [v1.0.0](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0) · Apple Silicon + Intel

Abra a imagem de disco, arraste o **Hi Skydive** para **Aplicativos** e abra-o nessa pasta. O instalador Universal 2 tem assinatura Developer ID e foi autenticado pela Apple. Não é preciso ter o Xcode nem conta de desenvolvedor.

Requer macOS 26 ou superior, o modelo de ditado **en_US** instalado e o [Skydive no ChatGPT para Mac](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac). Abra o Skydive uma vez e deixe-o em segundo plano.

[Notas da versão e soma de verificação](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0)

### Compilar a partir do código

Requer Swift 6.2 ou superior e o SDK do macOS 26 ou superior.

```sh
git clone https://github.com/occcat/hi-skydive.git
cd hi-skydive
./build --local
open "Hi Skydive.app"
```

Os comandos criam um app assinado localmente na pasta do projeto. Você não precisa de conta de desenvolvedor, chave de API ou arquivo `.env`.

<a id="first-use"></a>

## Primeiros passos

Se você compilou o app, abra **使用引导…** na barra de menus. Autorize **麦克风** (microfone) e **辅助功能** (acessibilidade). Escolha **试试口令** para praticar no Mac ou **开始使用** para concluir. Confira as permissões em **权限设置**. Se baixou a versão 1.0.0, siga as etapas 1 e 2.

1. Clique no microfone da barra de menus. A interface está em chinês simplificado. Escolha **允许辅助功能…** e permita o acesso do Hi Skydive em Ajustes do Sistema → Privacidade e Segurança → Acessibilidade.
2. No mesmo menu, escolha **允许麦克风…** e autorize o microfone.
3. Quando o ícone estiver preenchido, diga apenas **Hi Skydive**. Aguarde **Talk or type** antes de fazer o pedido. O áudio da transição não é encaminhado.
4. Use **暂停监听** para pausar e **恢复监听** para retomar. **退出 Hi Skydive** encerra o assistente sem interromper a conversa no Skydive.

## Confira o funcionamento

Pause o app antes de testar pelo Terminal. Ele pode precisar de permissões próprias.

```sh
./run --check
./run --dry-run
```

O primeiro comando verifica permissões, modelo e estado do Skydive. O segundo termina após reconhecer a frase. `./run --wake` inicia uma sessão de voz real. Use `swift test` e `./test` para os testes unitários e de áudio sintético.

## Privacidade e limites

Enquanto aguarda a frase, o app processa áudio no Mac. Outras vozes e gravações podem ativá-lo. Não há autenticação de voz. A conversa seguinte usa as permissões e os serviços do Skydive. A integração depende dos controles em inglês. Se a voz não começar em cerca de dez segundos, procure **Speak to Skydive**.

[Configuração e início automático](docs/setup.md) · [Desenvolvimento](docs/development.md) · [Testes](docs/testing.md)

## Contribuições

Não aceitamos pull requests externos. Se tiver uma ideia, você pode [criar um fork deste repositório](https://github.com/occcat/hi-skydive/fork) e desenvolvê-la na sua própria versão.
