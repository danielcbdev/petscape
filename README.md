<p align="center">
  <img src="docs/assets/readme/hero.gif" width="900" alt="PetScape: a grey cartoon cat walks along the top of a code window on a purple-to-peach desktop, under the title 'PetScape — tiny pets that live on your Mac'">
</p>

<p align="center">
  <a href="https://github.com/danielcbdev/petscape/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/danielcbdev/petscape?style=for-the-badge&color=7c4dff&label=release"></a>
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-1f1f1f?style=for-the-badge&logo=apple&logoColor=white">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-f05138?style=for-the-badge&logo=swift&logoColor=white">
  <img alt="Zero dependencies" src="https://img.shields.io/badge/dependencies-0-2ea44f?style=for-the-badge">
  <img alt="No telemetry" src="https://img.shields.io/badge/telemetry-none-ff8a65?style=for-the-badge">
  <a href="LICENSE"><img alt="MIT source" src="https://img.shields.io/badge/source-MIT-blue?style=for-the-badge"></a>
</p>

<h3 align="center">Your Dock just got a new resident. 🐾</h3>

<p align="center">
  A tiny cat moves into your Mac. It patrols the Dock, climbs the edges of your screen,<br>
  naps on your windows and dances when the music starts, while every click goes straight<br>
  through to your work.
</p>

<p align="center">
  <a href="#install"><b>Install</b></a> ·
  <a href="#a-day"><b>A day on your desktop</b></a> ·
  <a href="#repertoire"><b>Animations</b></a> ·
  <a href="#privacy"><b>Privacy</b></a> ·
  <a href="#custom-pets"><b>Custom pets</b></a> ·
  <a href="#developers"><b>Developers</b></a>
</p>

---

<a id="install"></a>

## ⚡ Install in one line

Open **Terminal**, paste, press Return:

```bash
curl -fsSL https://raw.githubusercontent.com/danielcbdev/petscape/main/scripts/install.sh | bash
```

Then look for the **paw icon in your menu bar**. PetScape has no Dock icon.

| | What the installer does |
|:-:|---|
| 🔎 | Finds the latest [GitHub release](https://github.com/danielcbdev/petscape/releases/latest) and downloads its universal ZIP over HTTPS |
| 🧾 | Checks the SHA-256 against the release's `SHA256SUMS`, plus the app's bundle identifier and code signature |
| 📦 | Quits a running PetScape and installs **PetScape.app** into `/Applications` (or `~/Applications` if that is not writable) |
| 🚀 | Opens it. If any check fails, nothing is installed and your existing copy is kept |

Run the same command again to upgrade. Options go after `bash -s --`:
`--version X.Y.Z`, `--dir PATH`, `--no-launch` or `--uninstall`. Uninstalling keeps your
settings and installed packs.

> [!IMPORTANT]
> **What you are trusting.** PetScape is free and open source, and the project has no paid Apple
> Developer account. Its builds are ad-hoc signed and **not notarized by Apple**. `curl` downloads
> are not marked as coming from the internet, so an app installed this way opens without Apple's
> verification prompt. The installer **never** uses `sudo`, never changes Gatekeeper or any other
> security setting, and never removes or edits file attributes. As with any script piped to `bash`,
> running it means you trust this repository and its releases.
> [Read the script](scripts/install.sh) first if you like. The checksum comes from the same
> release, so it catches corruption but does not independently prove where the file came from.

Requires **macOS 14 or later**, on Apple silicon or Intel. Builds are universal (arm64 + x86_64);
native Intel execution has not been verified on real hardware yet.

<details>
<summary><b>📀 Prefer a disk image? DMG and ZIP downloads</b></summary>

<br>

Every [release](https://github.com/danielcbdev/petscape/releases/latest) also ships a universal
**DMG** with an Applications shortcut, an alternative **ZIP**, per-format `.sha256` files,
`SHA256SUMS` and release notes. Drag **PetScape.app** onto **Applications**, eject the disk image
and open the app from Applications. `INSTALL-FIRST.txt` in the disk image opens in TextEdit.

Files downloaded in a browser are quarantined, so macOS may say **“Apple could not verify
PetScape.app is free of malware”** (pt-BR: **“A Apple não pôde verificar se o item PetScape.app
está livre de algum malware”**). If you independently trust the official download and accept the
risk:

1. Try opening **PetScape** from Applications once, then dismiss the warning.
2. Open **System Settings → Privacy & Security**, scroll to **Security** and click **Open Anyway**
   next to the PetScape message (pt-BR: **Ajustes do Sistema → Privacidade e Segurança → Abrir
   Mesmo Assim**).
3. Authenticate if asked and confirm **Open**. This approval applies only to this app.

That is your own security exception, not Apple verification. See
[Apple's instructions](https://support.apple.com/en-us/102445). If macOS reports malware or damage,
or the option is missing, stop and ask your administrator.

After mounting or extracting, `shasum -a 256 -c CONTENTS.sha256` in that folder checks every file
in the package.

</details>

<details>
<summary><b>🇧🇷 Instalação em português</b></summary>

<br>

Abra o **Terminal**, cole o comando abaixo e pressione Return:

```bash
curl -fsSL https://raw.githubusercontent.com/danielcbdev/petscape/main/scripts/install.sh | bash
```

O instalador baixa a versão mais recente, confere o SHA-256 e a assinatura, instala o
**PetScape.app** em Aplicativos e o abre. Procure o **ícone de pata na barra de menus**. Para
atualizar, rode o mesmo comando. Para remover, use `bash -s -- --uninstall` no fim do comando.

O PetScape é assinado ad-hoc e **não é notarizado pela Apple**. O instalador nunca usa `sudo` nem
altera configurações de segurança. Rodá-lo significa confiar neste repositório e nas suas releases.
Veja o [guia completo em português](docs/development/install.md#português-do-brasil).

</details>

---

<a id="a-day"></a>

## 🗓️ A day on your desktop

<table>
  <tr>
    <td width="58%"><img src="docs/assets/readme/dockwalk.gif" alt="The cat walks along the Dock, which is blurred in the recording"></td>
    <td>
      <h3>☀️ 09:00 · Morning patrol</h3>
      Strolls along the Dock with its paws right on the shelf, turns around at the edges and stops
      to look around. Hidden Dock or Dock on the side? It walks along the
      bottom of the screen instead.
    </td>
  </tr>
  <tr>
    <td>
      <h3>🧗 11:30 · Parkour hour</h3>
      Jumps, climbs the edges of the screen, hangs on, then drops and lands. A fixed 60 Hz
      simulation drives the physics, so every hop has weight and a soft landing.
    </td>
    <td width="42%" align="center"><img src="docs/assets/readme/climb.gif" width="250" alt="The cat climbs the right edge of the screen and drops back down next to a window"></td>
  </tr>
  <tr>
    <td><img src="docs/assets/readme/rooftop.gif" alt="The cat walks along the top edge of a code editor window"></td>
    <td>
      <h3>🏙️ 14:00 · Rooftop walk</h3>
      Turn on <b>Interact with windows</b> and your windows become its rooftops. The cat jumps up,
      climbs a window side and walks along the top edge. It only reads window <i>positions</i>,
      never titles or contents, and never moves, focuses or clicks another app's windows.
    </td>
  </tr>
  <tr>
    <td>
      <h3>🫳 16:00 · Hands-on break</h3>
      Click and drag to pick the cat up. It dangles, wriggles and, when you let go, falls with real
      gravity. With window interaction on, drop it on a window and it carries on from there. Clicks anywhere else pass straight
      through to your apps, and PetScape never steals keyboard focus.
    </td>
    <td><img src="docs/assets/readme/pickup.gif" alt="The cat is lifted with the mouse, dropped onto a window and walks along its top"></td>
  </tr>
  <tr>
    <td><img src="docs/assets/readme/dance.gif" alt="The cat dances next to a code window"></td>
    <td>
      <h3>🪩 18:00 · Dance party</h3>
      Turn on <b>Dance to music</b> and the cat dances when music plays on your Mac. The sound is
      analyzed locally, in memory, and is never saved or sent. Not in the mood to grant access?
      Choose <b>Dance</b> from the paw menu any time.
    </td>
  </tr>
</table>

---

<a id="repertoire"></a>

## 🎞️ The whole repertoire

<p align="center">
  <img src="docs/assets/readme/flipbook.gif" width="640" alt="Grid of twelve looping cat animations: walk, idle, curious, dance, jump start, jump, fall, landing, climb, picked up, held and cleanup">
</p>

<p align="center"><i>Twelve hand-tuned clips, each with its own frame timing, anchors and events,<br>all declared in <code>character.json</code> data, not code.</i></p>

---

## 🎛️ Make it yours

Everything lives behind the paw icon: **Settings…**, **Dance / Stop Dance**, **Hide / Show**,
**Pause / Resume** and **Quit** (⌘Q).

| Section | What you can tune |
|---|---|
| 🐱 **Pets** | Add or remove pets. Each installed character gets its own pet with independent movement. Dance and Stop Dance per pet. Install character packs |
| 🧠 **Behavior** | Autonomous activities, jumping, resting, expressions, Dance to music, Restart Music Detection |
| 🎨 **Appearance** | Shared size and speed, plus a Dock offset adjustment (−40…+40 pt) for pixel-perfect paws |
| 🖱️ **Interaction** | Cursor reactions, click and drag, optional window interaction |
| ⚙️ **General** | Pause and hide, Wake Pet, launch at login, Restore Defaults |

Settings apply immediately and survive relaunches. The interface speaks **English** and
**Brazilian Portuguese**, following your Mac's preferred languages.

---

<a id="privacy"></a>

## 🔒 Polite by design

PetScape is built to be **seen, not felt**:

- 🚫 **Local only:** no backend, accounts, payments, network requests or telemetry.
- 🪟 **Never in the way:** transparent overlays that never become the active window and never
  cover full-screen apps.
- 🔋 **Lightweight:** the simulation and rendering stop completely while paused or hidden, during
  sleep, screen lock and on full-screen Spaces.
- 🙅 **No unnecessary permissions:** walking, cursor play and manual dancing need **no** special
  permission. PetScape never asks for Screen Recording, microphone, Input Monitoring, Automation or
  Full Disk Access.

The optional extras ask only when you switch them on:

| Feature | Permission | Scope |
|---|---|---|
| 🏙️ Interact with windows | Accessibility | Window positions only, never titles or contents, never controls other apps |
| 🪩 Dance to music | System Audio Recording (macOS 14.2+) | Classified locally in memory, never saved or sent |
| 🌅 Launch at login | Login Items | A regular macOS login item you can remove at any time |

Full details in the [permission flows](docs/specifications/permissions.md).

---

<a id="custom-pets"></a>

## 🧩 Bring your own pet

Characters are **data, not plug-ins**: a folder with a schema-v1 `character.json` and PNG frames.

1. Prepare a folder with `character.json` at its root and every PNG it references.
2. Choose **Settings → Pets → Install Character Pack…** and select the folder. PetScape validates
   it before copying.
3. Choose **Add** in the catalog. Each unique character gets its own independent pet.

Packs live in `~/Library/Application Support/PetScape/Characters/<character-id>`. Duplicate IDs
are rejected. To uninstall a pack, quit PetScape, delete its folder and relaunch. Start with the
[animation schema](docs/specifications/animation-schema.md) and the
[import limits](docs/planning/milestones.md#m19--character-pack-discovery-and-installation).

---

## 🩺 Troubleshooting

<details>
<summary><b>No pet on screen</b></summary>

Check **Show Pet** and **Resume** in the paw menu, then **Settings → Pets** for an active
character or a load error. Full-screen Spaces and system suspension hide pets on purpose.
</details>

<details>
<summary><b>Music is playing but the cat won't dance</b></summary>

Turn on autonomous activities, confirm System Audio Recording access, then use **Settings →
Behavior → Restart Music Detection**. Detection recovers on its own after an output-device change.
Manual **Dance** works without audio access.
</details>

<details>
<summary><b>The cat never visits my windows</b></summary>

Turn on **Interact with windows** and allow PetScape in **System Settings → Privacy & Security →
Accessibility**. While access is missing, Settings shows a warning with an **Open Accessibility
Settings** button. The cat needs a window with a visible side to climb.
</details>

<details>
<summary><b>Paws float above or sink into the Dock</b></summary>

Adjust **Settings → Appearance → Dock offset**. Dock placement is estimated with public APIs only.
</details>

More help: the [installation guide](docs/development/install.md) and
[debugging notes](docs/development/debugging.md). Report bugs in
[Issues](https://github.com/danielcbdev/petscape/issues) with your macOS version, architecture,
PetScape version and steps to reproduce. Leave out private information.

---

<a id="developers"></a>

## 🛠️ For developers

```bash
git clone https://github.com/danielcbdev/petscape.git
cd petscape
make run
```

Needs Xcode 26+ (Swift 6.2+). There is no package-manager bootstrap and there are **no third-party
dependencies**. You can also open `PetScape.xcodeproj` and run the shared `PetScape` scheme.

```text
PetScape/                        SwiftUI app shell, menu and Settings
Packages/PetScapeKit/Sources/
  PetScapeCore/                  Pure Swift: world, behavior, physics, animation
  PetScapePlatform/              macOS adapters: screens, Dock, permissions, preferences
  PetScapeRendering/             Core Animation overlays and frame resources
  PetScapeRuntime/               Main-actor orchestration and pet lifecycle
assets/characters/               Original character art and manifests
scripts/                         Installer, release tooling and their tests
docs/                            Product, architecture, specs, plans and evidence
```

A fixed 60 Hz simulation produces snapshots that Core Animation only displays. Platform and
Rendering never import each other and meet in Runtime. Read the
[architecture overview](docs/architecture/overview.md) and the [ADRs](docs/decisions/README.md).

<details>
<summary><b>Commands and quality gates</b></summary>

<br>

| Command | Purpose |
|---|---|
| `make run` | Build and launch the Debug app |
| `make build` / `make build-release` | Debug build / optimized universal Release build with strict warnings |
| `make test-core` | Swift package tests (Core, Platform, Rendering, Runtime) |
| `make test` | Package tests, then app and UI tests |
| `make lint` / `make format` | Check / apply Swift formatting and module boundaries |
| `python3 -B -m unittest discover -s scripts/tests -v` | Release and installer tooling tests |

UI tests need a working macOS Automation Mode session; see
[setup](docs/development/setup.md#ui-tests-and-automation-mode). The owner-approved V8 artwork
baseline pins all 134 image hashes. Its 48 accepted findings are reported as Swift Testing known
issues, and any new or changed finding fails. Details are in the
[M21 record](docs/planning/m21-implementation.md).

</details>

<details>
<summary><b>Building a release</b></summary>

<br>

One script drives both local and GitHub Actions packaging:

```bash
scripts/release.sh 1.0.4 14              # strict: every gate must pass
scripts/release.sh 1.0.4 14 --rehearsal  # diagnostic only, never distribute
```

It runs every gate and archives a universal Release build with ad-hoc signing. It builds the DMG and
ZIP with notes, install guides and checksums, then mounts or extracts them and verifies them again.
The manual [release workflow](.github/workflows/release.yml) defaults to `publish=false` and only
drafts a release from an existing tag. See the [release runbook](docs/development/release.md).

</details>

| Topic | Read |
|---|---|
| Ground rules for contributors and agents | [AGENTS.md](AGENTS.md), [conventions](docs/development/conventions.md), [testing](docs/development/testing.md) |
| Product and roadmap | [Vision](docs/product/vision.md), [requirements](docs/product/requirements.md), [roadmap](docs/product/roadmap.md) |
| Plans and status | [Milestones](docs/planning/milestones.md), [acceptance criteria](docs/planning/acceptance-criteria.md) |
| What changed | [CHANGELOG](CHANGELOG.md) |
| Everything else | [Documentation index](docs/README.md) |

---

## 📜 License

Source code: [MIT](LICENSE). The bundled artwork is distributed with PetScape with the owner's
authorization; its rights are **reserved** and it is **not** covered by the MIT license. See
[ARTWORK-LICENSE.md](ARTWORK-LICENSE.md). Imported packs follow their own authors' terms.

<p align="center">
  <img src="assets/characters/cat/walk/walk_preview.gif" width="96" alt="The original prototype walk cycle of the PetScape cat"><br>
  <sub>Made with Swift, Core Animation and a lot of cat-watching. 🐾</sub>
</p>
