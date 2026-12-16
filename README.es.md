<div align="center">

<img src="docs/assets/banner.svg" alt="Hi Skydive" width="100%">

**Di «Hi Skydive» para empezar a hablar con Skydive en tu Mac sin usar Siri.**

<p>
  <a href="https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg"><img src="https://img.shields.io/badge/Descargar%20para%20macOS-v1.0.0%20DMG-1266BC?style=for-the-badge&amp;logo=apple&amp;logoColor=white&amp;labelColor=101722" alt="Descargar para macOS · v1.0.0 DMG"></a>
</p>

<p><a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.pt.md">Português</a> · <b>Español</b> · <a href="README.fr.md">Français</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a></p>

<p><a href="#install">Instalación</a> · <a href="#first-use">Primeros pasos</a> · <a href="docs/setup.md">Solución de problemas</a> · <a href="docs/testing.md">Pruebas</a> · <a href="LICENSE">Licencia MIT</a></p>

</div>

Hi Skydive es una aplicación independiente de la barra de menús para [Skydive en ChatGPT para Mac](https://openai.com/index/meet-skydive/). Reconoce la frase en tu Mac, libera el micrófono y pide a Skydive que active la entrada de voz.

## Funciones

- **Reconocimiento local.** Utiliza el modelo de dictado de inglés de EE. UU. de macOS. No guarda grabaciones ni transcripciones.
- **Acceso directo a la voz.** Da prioridad a **Session → Start Voice**, ya que el atajo habitual puede volver a abrir un campo de texto.
- **Respeto por la sesión actual.** Espera a que termine la conversación y mantiene el silencio si has desactivado el micrófono.
- **Barra de menús y Dock.** Consulta el estado, pausa la escucha, reanúdala o sal de la aplicación. El arranque al iniciar sesión es opcional.

<a id="install"></a>

## Instalación

**Hi Skydive solo es compatible con macOS. No se admite Windows.**

**[Descargar el DMG](https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg)** · [v1.0.0](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0) · Apple Silicon + Intel

Abre la imagen de disco, arrastra **Hi Skydive** a **Aplicaciones** y ábrelo desde esa carpeta. El instalador Universal 2 está firmado con Developer ID y notarizado por Apple. No necesitas Xcode ni una cuenta de desarrollador.

Necesitas macOS 26 o posterior, el modelo de dictado **en_US** instalado y [Skydive en ChatGPT para Mac](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac). Abre Skydive una vez y déjalo en segundo plano.

[Notas de la versión y suma de verificación](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0)

### Compilar desde el código fuente

Necesitas Swift 6.2 o posterior y el SDK de macOS 26 o posterior.

```sh
git clone https://github.com/occcat/hi-skydive.git
cd hi-skydive
./build --local
open "Hi Skydive.app"
```

Los comandos crean una aplicación firmada localmente en la carpeta del proyecto. No necesitas cuenta de desarrollador, clave de API ni archivo `.env`.

<a id="first-use"></a>

## Primeros pasos

Si compilaste la aplicación, abre **使用引导…** en la barra de menús. Autoriza **麦克风** (micrófono) y **辅助功能** (accesibilidad). Elige **试试口令** para practicar en tu Mac o **开始使用** para terminar. Puedes revisar los permisos en **权限设置**. Si descargaste la versión 1.0.0, sigue los pasos 1 y 2.

1. Haz clic en el micrófono de la barra de menús. La interfaz está en chino simplificado. Elige **允许辅助功能…** y autoriza Hi Skydive en Ajustes del Sistema → Privacidad y seguridad → Accesibilidad.
2. En el mismo menú elige **允许麦克风…** y permite el acceso al micrófono.
3. Cuando el icono aparezca relleno, di solo **Hi Skydive**. Espera a que aparezca **Talk or type** antes de hacer tu petición. El audio de la transición no se envía.
4. Usa **暂停监听** para pausar y **恢复监听** para reanudar. **退出 Hi Skydive** cierra el asistente sin interrumpir la conversación en Skydive.

## Comprobar el funcionamiento

Pausa la aplicación antes de probar el micrófono desde Terminal. Es posible que Terminal solicite sus propios permisos.

```sh
./run --check
./run --dry-run
```

El primer comando comprueba permisos, modelo y estado. El segundo finaliza al reconocer la frase. `./run --wake` inicia una sesión de voz real. Usa `swift test` y `./test` para las pruebas unitarias y de audio sintético.

## Privacidad y límites

Durante la escucha, el audio se procesa en el Mac. Otras voces o grabaciones pueden activar el asistente. No verifica la identidad del hablante. La conversación posterior depende de los servicios y permisos de Skydive. La integración usa los controles en inglés. Si la voz no se activa en unos diez segundos, busca **Speak to Skydive**.

[Configuración e inicio automático](docs/setup.md) · [Desarrollo](docs/development.md) · [Pruebas](docs/testing.md)

## Contribuciones

No aceptamos pull requests externas. Si tienes una idea, puedes [crear un fork de este repositorio](https://github.com/occcat/hi-skydive/fork) y desarrollarla en tu propia versión.
