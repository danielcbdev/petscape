# Installing PetScape

## English

PetScape is a universal app for Apple silicon and Intel Macs running macOS 14 or later.
No Xcode, Git, Python or source checkout is required.

### Recommended: one command

Open **Terminal** and run:

```bash
curl -fsSL https://raw.githubusercontent.com/danielcbdev/petscape/main/scripts/install.sh | bash
```

The [installer](../../scripts/install.sh) finds the latest GitHub release, downloads its ZIP over
HTTPS, checks the SHA-256 against the release's `SHA256SUMS`, checks the app's bundle identifier
and code signature, quits a running PetScape, installs **PetScape.app** into **/Applications**
(or **~/Applications** if /Applications is not writable) and opens it. If any check fails, nothing
is installed and an existing copy is kept. Look for the **paw icon in the menu bar**; there is no
Dock icon. Open **Settings…** from the paw.

Run the same command again to upgrade. Options go after `bash -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/danielcbdev/petscape/main/scripts/install.sh | bash -s -- --uninstall
```

`--version X.Y.Z` installs a specific release, `--dir PATH` chooses the folder, `--no-launch`
skips opening the app and `--uninstall` removes the app while keeping settings and installed
packs (it prints how to delete those too).

**What you are trusting.** PetScape is ad-hoc signed and not notarized by Apple: the project has
no paid Apple Developer account. macOS checks notarization when it first opens an app that a
browser, Mail or AirDrop marked as downloaded from the internet. `curl` does not add that mark, so
an app installed this way opens without Apple's verification prompt. The installer does not use
`sudo`, does not change Gatekeeper or any other security setting and does not remove or edit file
attributes. Running it means you trust this project's GitHub repository and releases, as with any
script piped to `bash`. You can [read the script](../../scripts/install.sh) first. The checksum
comes from the same release as the ZIP, so it detects corruption but is not an independent
authentication of the source.

### Alternative: disk image (DMG)

Download `PetScape-VERSION-BUILD-universal.dmg` from the
[latest release](https://github.com/danielcbdev/petscape/releases/latest), open it, drag
**PetScape.app** to **Applications**, eject the disk image and open **Applications → PetScape**.
Quit any running PetScape before replacing it. The release also offers a ZIP; extract it and drag
the app to Applications. Each file has its own `.sha256`; the combined `SHA256SUMS` covers both.

A DMG or ZIP downloaded with a browser is marked as downloaded, so macOS may say **“Apple could
not verify PetScape.app is free of malware”**. If you independently trust the official source and
accept the risk:

1. Try opening PetScape from Applications once and dismiss the warning.
2. Open **System Settings → Privacy & Security**, scroll to **Security**, then choose **Open Anyway**
   for PetScape if macOS offers it.
3. Authenticate if asked and confirm **Open** in the next dialog.

This is your app-specific approval, not notarization or Apple verification. If macOS reports that
the app will damage your computer, says it is damaged, or offers no override, stop and consult the
project owner/administrator. Availability depends on OS/device policy. Follow
[Apple's guidance](https://support.apple.com/en-us/102445).

### Upgrades and notes

Replacing the app preserves preferences/installed packs in your user account intentionally;
there is no automatic updater or downgrade migration guarantee. Optional window interaction and
music detection have separate consent flows; an ad-hoc update can require reauthorizing optional
permissions and reviewing the login item. Basic overlay/manual behavior needs no privacy permission.

Both packages contain `CONTENTS.sha256` for an optional internal check with
`shasum -a 256 -c CONTENTS.sha256` from the mounted/extracted folder. `INSTALL-FIRST.txt` is this
guide in native-readable plain text for TextEdit. The current artwork's exact hashes and accepted
known visual findings are recorded in `ARTWORK-ACCEPTANCE.json`. Clean-machine installation,
native Intel execution, older supported OS and managed policies remain unverified.

## Português do Brasil

O PetScape é universal para Macs Apple silicon e Intel com macOS 14 ou posterior. Não é necessário
Xcode, Git, Python nem baixar o código do projeto.

### Recomendado: um comando

Abra o **Terminal** e execute:

```bash
curl -fsSL https://raw.githubusercontent.com/danielcbdev/petscape/main/scripts/install.sh | bash
```

O [instalador](../../scripts/install.sh) encontra a release mais recente no GitHub, baixa o ZIP por
HTTPS, confere o SHA-256 com o `SHA256SUMS` da release, confere o identificador e a assinatura do
app, encerra um PetScape em execução, instala o **PetScape.app** em **/Applications** (ou em
**~/Applications** se /Applications não permitir escrita) e abre o app. Se qualquer verificação
falhar, nada é instalado e uma cópia existente é mantida. Procure o **ícone de pata na barra de
menus**; não há ícone no Dock. Abra **Ajustes…** pela pata.

Execute o mesmo comando para atualizar. Opções vão depois de `bash -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/danielcbdev/petscape/main/scripts/install.sh | bash -s -- --uninstall
```

`--version X.Y.Z` instala uma release específica, `--dir CAMINHO` escolhe a pasta, `--no-launch`
não abre o app e `--uninstall` remove o app mantendo ajustes e pacotes instalados (e mostra como
apagá-los também).

**Em quem você está confiando.** O PetScape tem assinatura ad-hoc e não é notarizado pela Apple:
o projeto não tem conta paga de desenvolvedor Apple. O macOS verifica a notarização ao abrir pela
primeira vez um app que um navegador, o Mail ou o AirDrop marcaram como baixado da internet. O
`curl` não adiciona essa marca, então o app instalado assim abre sem o aviso de verificação da
Apple. O instalador não usa `sudo`, não altera o Gatekeeper nem outra configuração de segurança e
não remove nem edita atributos de arquivos. Executá-lo significa confiar no repositório e nas
releases deste projeto no GitHub, como qualquer script enviado ao `bash`. Você pode
[ler o script](../../scripts/install.sh) antes. O checksum vem da mesma release do ZIP: detecta
corrupção, mas não autentica a origem de forma independente.

### Alternativa: imagem de disco (DMG)

Baixe `PetScape-VERSÃO-BUILD-universal.dmg` na
[release mais recente](https://github.com/danielcbdev/petscape/releases/latest), abra, arraste o
**PetScape.app** para **Aplicativos**, ejete a imagem e abra **Aplicativos → PetScape**. Encerre
qualquer PetScape em execução antes de substituir. A release também oferece um ZIP; extraia e
arraste o app para Aplicativos. Cada arquivo tem seu `.sha256`; o `SHA256SUMS` cobre os dois.

Um DMG ou ZIP baixado pelo navegador fica marcado como baixado, então o macOS pode mostrar **“A
Apple não pôde verificar se o item PetScape.app está livre de algum malware capaz de danificar o
Mac ou comprometer sua privacidade”**. Se você confia na origem oficial e aceita o risco:

1. Tente abrir PetScape em Aplicativos uma vez e feche o aviso.
2. Acesse **Ajustes do Sistema → Privacidade e Segurança**, role até **Segurança** e escolha
   **Abrir Mesmo Assim** para o PetScape, se a opção estiver disponível.
3. Autentique-se se solicitado e confirme **Abrir** na próxima janela.

Essa aprovação é específica do app, não é notarização nem verificação da Apple. Se o macOS disser
que o app danificará o computador, estiver danificado ou não oferecer a opção de abertura, pare e
consulte o responsável/administrador. A disponibilidade depende da versão e política do Mac.
Consulte as [orientações da Apple](https://support.apple.com/pt-br/102445).

### Atualização e observações

Preferências e pacotes permanecem na sua conta ao substituir o app; não há atualização automática
ou garantia de migração ao voltar de versão. Permissões opcionais e item de início de sessão podem
exigir nova revisão após uma atualização ad-hoc.

Os pacotes contêm `CONTENTS.sha256` para conferir os arquivos internos com
`shasum -a 256 -c CONTENTS.sha256`. `INSTALL-FIRST.txt` abre este guia no TextEdit. O registro
`ARTWORK-ACCEPTANCE.json` documenta as imagens e os achados visuais aceitos. Instalação em Mac limpo,
execução nativa em Intel e comportamento em sistemas antigos/dispositivos gerenciados permanecem
não verificados.
