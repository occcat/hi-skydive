<div align="center">

<img src="docs/assets/banner.svg" alt="Hi Skydive" width="100%">

**Mac에서 “Hi Skydive”라고 말하면 Siri 없이 Skydive 음성 입력을 시작합니다.**

<p>
  <a href="https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg"><img src="https://img.shields.io/badge/macOS%EC%9A%A9%20%EB%8B%A4%EC%9A%B4%EB%A1%9C%EB%93%9C-v1.0.0%20DMG-1266BC?style=for-the-badge&amp;logo=apple&amp;logoColor=white&amp;labelColor=101722" alt="macOS용 다운로드 · v1.0.0 DMG"></a>
</p>

<p><a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · <b>한국어</b> · <a href="README.pt.md">Português</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a></p>

<p><a href="#install">설치</a> · <a href="#first-use">빠른 시작</a> · <a href="docs/setup.md">문제 해결</a> · <a href="docs/testing.md">테스트</a> · <a href="LICENSE">MIT 라이선스</a></p>

</div>

Hi Skydive는 [Mac용 ChatGPT의 Skydive](https://openai.com/index/meet-skydive/)와 함께 쓰는 독립 개발 메뉴 막대 앱입니다. Mac에서 호출어를 감지하면 마이크를 놓고 Skydive에 음성 입력을 요청합니다.

## 주요 기능

- **기기 내 인식** · macOS의 미국 영어 받아쓰기 모델을 사용합니다. 녹음이나 받아쓰기 내용은 저장하지 않습니다.
- **음성 입력 시작** · 마지막 입력 모드에 따라 텍스트 창이 열릴 수 있어 **Session → Start Voice** 메뉴를 우선 사용합니다.
- **기존 대화 보호** · 음성 세션이 끝날 때까지 기다리며 음소거를 임의로 해제하지 않습니다.
- **메뉴 막대와 Dock** · 상태를 확인하고 일시 정지하거나 다시 시작할 수 있습니다. 로그인 시 자동 실행은 선택 사항입니다.

<a id="install"></a>

## 설치

**Hi Skydive는 macOS만 지원합니다. Windows는 지원하지 않습니다.**

**[DMG 다운로드](https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg)** · [v1.0.0](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0) · Apple Silicon + Intel

디스크 이미지를 열고 **Hi Skydive** 를 응용 프로그램 폴더로 드래그한 다음 그곳에서 실행하세요. Universal 2 설치 파일은 Developer ID로 서명되었으며 Apple 공증을 받았습니다. Xcode나 개발자 계정은 필요하지 않습니다.

macOS 26 이상, 설치된 **en_US** 받아쓰기 모델, [Mac용 ChatGPT의 Skydive](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)가 필요합니다. Skydive를 한 번 열고 백그라운드에서 실행해 두세요.

[릴리스 노트 및 체크섬](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0)

### 소스에서 빌드

Swift 6.2 이상과 macOS 26 이상 SDK가 필요합니다.

```sh
git clone https://github.com/occcat/hi-skydive.git
cd hi-skydive
./build --local
open "Hi Skydive.app"
```

프로젝트 폴더에 로컬 서명된 앱이 생성됩니다. 개발자 계정, API 키, `.env` 파일은 필요하지 않습니다.

<a id="first-use"></a>

## 빠른 시작

소스에서 빌드한 경우 메뉴 막대에서 **使用引导…** 를 열고 **麦克风** (마이크)과 **辅助功能** (손쉬운 사용)을 차례로 허용하세요. **试试口令** 으로 Mac에서 연습하거나 **开始使用** 을 눌러 설정을 마칠 수 있습니다. 권한은 **权限设置** 에서 다시 확인할 수 있습니다. 다운로드한 v1.0.0은 아래 1~2단계에 따라 설정하세요.

1. 메뉴 막대의 마이크를 클릭합니다. 현재 앱은 중국어 간체로 표시됩니다. **允许辅助功能…** 을 선택한 뒤 시스템 설정의 개인정보 보호 및 보안에서 Hi Skydive에 손쉬운 사용 권한을 허용합니다.
2. 같은 메뉴에서 **允许麦克风…** 을 선택하고 마이크 권한을 허용합니다.
3. 마이크 아이콘이 채워지면 **Hi Skydive** 만 말합니다. **Talk or type** 이 표시되면 요청을 말하세요. 전환 중의 음성은 전달되지 않습니다.
4. **暂停监听** 으로 일시 정지하고 **恢复监听** 으로 재개합니다. **退出 Hi Skydive** 로 앱을 종료해도 기존 Skydive 대화는 계속됩니다.

## 동작 확인

메뉴 막대 앱을 일시 정지하고 터미널에서 실행하세요. 터미널은 별도의 권한이 필요할 수 있습니다.

```sh
./run --check
./run --dry-run
```

첫 명령은 권한, 모델, 앱 상태를 확인합니다. 두 번째 명령은 호출어를 한 번 인식한 뒤 종료합니다. `./run --wake` 는 실제 음성 세션을 시작합니다. `swift test` 와 `./test` 로 단위 테스트와 합성 음성 테스트를 실행할 수 있습니다.

## 개인정보 및 제한 사항

대기 중에는 기기에서 오디오를 분석합니다. 다른 사람의 목소리나 재생 중인 오디오에도 반응할 수 있으며 화자를 인증하지 않습니다. 이후 대화에는 Skydive의 권한과 서비스 약관이 적용됩니다. 영어 UI 레이블이 바뀌면 작동하지 않을 수 있습니다. 약 10초 뒤에도 음성 입력이 시작되지 않으면 **Speak to Skydive** 버튼을 확인하세요.

[설정 및 로그인 시 실행](docs/setup.md) · [개발 가이드](docs/development.md) · [테스트](docs/testing.md)

## 기여 안내

외부 풀 리퀘스트는 받지 않습니다. 아이디어가 있다면 [이 저장소를 포크](https://github.com/occcat/hi-skydive/fork)하여 직접 구현해 보세요.
