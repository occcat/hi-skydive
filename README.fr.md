<div align="center">

<img src="docs/assets/banner.svg" alt="Hi Skydive" width="100%">

**Dites « Hi Skydive » pour parler à Skydive sur votre Mac, sans passer par Siri.**

<p>
  <a href="https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg"><img src="https://img.shields.io/badge/T%C3%A9l%C3%A9charger%20pour%20macOS-v1.0.0%20DMG-1266BC?style=for-the-badge&amp;logo=apple&amp;logoColor=white&amp;labelColor=101722" alt="Télécharger pour macOS · v1.0.0 DMG"></a>
</p>

<p><a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.pt.md">Português</a> · <a href="README.es.md">Español</a> · <b>Français</b> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a></p>

<p><a href="#install">Installation</a> · <a href="#first-use">Prise en main</a> · <a href="docs/setup.md">Dépannage</a> · <a href="docs/testing.md">Tests</a> · <a href="LICENSE">Licence MIT</a></p>

</div>

Hi Skydive est une application indépendante qui se loge dans la barre des menus et fonctionne avec [Skydive dans ChatGPT pour Mac](https://openai.com/index/meet-skydive/). Elle reconnaît la phrase sur votre Mac, libère le micro et demande à Skydive de démarrer la saisie vocale.

## Fonctionnalités

- **Reconnaissance locale.** Le modèle de dictée en anglais américain de macOS traite le son. L’application ne conserve ni enregistrement ni transcription.
- **Accès direct à la voix.** Elle privilégie **Session → Start Voice**, car le raccourci habituel peut rouvrir une zone de texte.
- **Respect de la session en cours.** Elle attend la fin de la conversation et ne réactive jamais un micro coupé.
- **Barre des menus et Dock.** Consultez l’état, suspendez ou reprenez l’écoute, ou quittez l’application. Le lancement à l’ouverture de session est facultatif.

<a id="install"></a>

## Installation

**Hi Skydive fonctionne uniquement sous macOS. Windows n’est pas pris en charge.**

**[Télécharger le DMG](https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg)** · [v1.0.0](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0) · Apple Silicon + Intel

Ouvrez l’image disque, faites glisser **Hi Skydive** vers **Applications**, puis lancez l’app depuis ce dossier. Le programme d’installation Universal 2 est signé avec Developer ID et validé par le service de notarisation d’Apple. Vous pouvez l’utiliser sans Xcode ni compte développeur.

Il faut macOS 26 ou ultérieur, le modèle de dictée **en_US** installé et [Skydive dans ChatGPT pour Mac](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac). Ouvrez Skydive une fois et laissez-le en arrière-plan.

[Notes de version et somme de contrôle](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0)

### Compiler les sources

La compilation requiert Swift 6.2 ou ultérieur et le SDK de macOS 26 ou ultérieur.

```sh
git clone https://github.com/occcat/hi-skydive.git
cd hi-skydive
./build --local
open "Hi Skydive.app"
```

Ces commandes créent une application signée localement dans le dossier du projet. Aucun compte développeur, aucune clé API et aucun fichier `.env` ne sont nécessaires.

<a id="first-use"></a>

## Prise en main

Si vous avez compilé l’application, ouvrez **使用引导…** dans la barre des menus. Autorisez **麦克风** (microphone) et **辅助功能** (accessibilité). Choisissez **试试口令** pour vous entraîner sur votre Mac ou **开始使用** pour terminer. Retrouvez les autorisations dans **权限设置**. Pour la version 1.0.0 téléchargée, suivez les étapes 1 et 2.

1. Cliquez sur le micro dans la barre des menus. L’interface est en chinois simplifié. Sélectionnez **允许辅助功能…** et autorisez Hi Skydive dans Réglages Système → Confidentialité et sécurité → Accessibilité.
2. Dans le même menu, choisissez **允许麦克风…** et autorisez l’accès au micro.
3. Dès que l’icône du micro est pleine, dites seulement **Hi Skydive**. Attendez **Talk or type** avant de formuler votre demande. Les paroles prononcées pendant la transition ne sont pas transmises.
4. Utilisez **暂停监听** pour suspendre l’écoute et **恢复监听** pour la reprendre. **退出 Hi Skydive** ferme l’assistant sans interrompre la conversation dans Skydive.

## Vérifier le fonctionnement

Suspendez l’écoute avant les essais dans Terminal. Terminal peut demander ses propres autorisations.

```sh
./run --check
./run --dry-run
```

La première commande vérifie les autorisations, le modèle et l’état de Skydive. La deuxième s’arrête après avoir reconnu la phrase. `./run --wake` démarre une vraie session vocale. Lancez `swift test` et `./test` pour les tests unitaires et les essais sur voix de synthèse.

## Confidentialité et limites

Pendant l’écoute, le Mac traite le son localement. La voix d’un tiers ou un enregistrement peut déclencher l’application. Elle ne vérifie pas l’identité de la personne qui parle. La suite de la conversation relève des autorisations et services de Skydive. L’intégration dépend des libellés anglais. Après dix secondes sans réponse, vérifiez le bouton **Speak to Skydive**.

[Configuration et lancement automatique](docs/setup.md) · [Développement](docs/development.md) · [Tests](docs/testing.md)

## Contributions

Nous n’acceptons pas les pull requests externes. Si vous avez une idée, vous pouvez [créer un fork de ce dépôt](https://github.com/occcat/hi-skydive/fork) et la développer dans votre propre version.
