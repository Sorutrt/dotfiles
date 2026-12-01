# dotfiles

## NixOS
```
sudo nixos-rebuild switch --flake ./#wsl
```

### mba2013

反映:
```
sudo nixos-rebuild switch --flake .#mba2013
```

確認:
```
systemctl status niri
```

### 壁紙

`niri` 起動時に `awww-daemon` を起動する。壁紙は
`~/Pictures/Wallpaper/` に置き、`Mod+Shift+W` で開く rofi から選択する。

### ターミナルと Firefox Nightly の言語

foot で起動するシェルとコマンドは英語（UTF-8）、Firefox Nightly の画面と
Web サイトへの言語指定は日本語優先にする。日本語入力は引き続き利用できる。

foot の変更は新しく開いたウィンドウから反映される。Firefox は
`sudo nixos-rebuild switch --flake .#tpe14`（mba2013 は `.#mba2013`）の後に
再起動する。初回起動時に、その Nightly ビルドに対応する日本語パックを
Mozilla から取得するため、ネット接続が必要。画面が英語のままなら、パックの
導入完了後にもう一度再起動する。

### tpe14 の音声入力

VoxType と量子化版 Moonshine Voice `tiny-ja` を使う。モデルはHome Managerで
取得・配置するため、設定の反映後に手動ダウンロードは不要。

`tiny-ja` はMoonshine Community Licenseのため、非商用用途に限られる。

```sh
systemctl --user restart voxtype
voxtype setup check
```

`Mod+V` を1回押すと録音を開始し、もう1回押すと停止して、認識した日本語を
カーソル位置へ入力する。

### tpe14 の指紋認証

設定を反映してから指紋を登録・確認する。指紋認証は画面ロック（gtklock）と
`sudo` にだけ適用し、従来のパスワード認証も利用できる。

```sh
sudo nixos-rebuild switch --flake .#tpe14
fprintd-enroll
fprintd-verify
```

確認するときは `sudo -k` の後に `sudo true` を実行し、画面ロックも解除してみる。

### 外出先から TPE14 の DeepSeek Harness Web を使う

Tailscale を有効にした後、TPE14 とスマートフォンを同じ tailnet に参加させる。DSH Web は loopback の 3080 番で起動し、Tailscale Serve 経由で tailnet 内に HTTPS 公開する。

```sh
sudo nixos-rebuild switch --flake .#tpe14
sudo tailscale up
```

TPE14 のログインを完了し、スマートフォンにも Tailscale を導入して同じアカウントでログインする。TPE14 の MagicDNS 名（例: `tpe14-nixos.<tailnet>.ts.net`）を確認し、次の `<magicdns-name>` をその名前に置き換えて DSH Web を起動する。

```sh
dsh web --no-open --public-url https://<magicdns-name> --trusted-host <magicdns-name>
```

DSH Web を起動したまま、別ターミナルで tailnet に公開する。

```sh
tailscale serve --bg 3080
tailscale serve status
```

`tailscale serve status` で HTTPS 公開を確認し、DSH が出力する起動 URL をスマートフォンで開く。起動 URL にはセッショントークンが含まれるため、共有しない。Serve は tailnet 内だけに公開される。公開用の `tailscale funnel` は使わない。

### 開発時
確認
```
nix eval .#nixosConfigurations.tpe14.config.system.build.toplevel.drvPath
sudo nixos-rebuild switch --flake ./#tpe14
```

Home Manager で `/home/nixos/dotfiles/nvim-jetpack` を `~/.config/nvim` に symlink する。

### tokf の更新

tokf のソースは `flake.lock` で固定している。更新するときは次を実行する。

```sh
nix flake update tokf
```

### Codex の更新

Codex は起動時には更新しない。npm と Codex を最新版へ更新するときだけ、ログイン後に次を実行する。

```sh
update-codex
```

### Kitesurf

Cloudflare Browser Run の Kitesurf は、Home Manager が追加する
`kitesurf-mcp` を介して Hermes と Codex から利用する。Cloudflare で
`Browser Rendering - Edit` 権限のカスタム API token を作成し、実値は
リポジトリやエージェント設定へ書かず、Hermes の秘密情報ファイルへ置く。

```sh
hermes config env-path
```

表示された `.env` に次の2変数を設定する。

```dotenv
CLOUDFLARE_ACCOUNT_ID=<account-id>
CLOUDFLARE_API_TOKEN=<api-token>
```

`kitesurf-mcp` はプロセス環境を優先し、未設定の場合は active profile の
Hermes `.env` を読む。Hermes と Codex の MCP server command には共通して
`kitesurf-mcp` を指定する。資格情報を設定した後、各クライアントを再起動する。


## Codex / Hermes / DeepSeek Harness のスキル

repo-managed skill は `agents/skills/` 配下に置き、Codex、Hermes、TPE14 の DeepSeek Harness で共有する。
ky0te1の収集・欠損調査・配備準備の知見は `agents/skills/private/ky0te1-operations/` に保持する。資金経路・policy比較の知見は `agents/skills/private/ky0te1-evaluation/` に保持する。Hermes固有のカード/TTY手順は移植せず、実際の再開点はky0te1リポジトリの `docs/NEXT_ACTION.md` を参照する。

- custom skill: `agents/skills/<skill-name>/`
- public skill: `agents/skills/public/<skill-name>/`
- `SKILL.md` を持つディレクトリが skill として公開対象になる

- NixOS: `home/common.nix` が `SKILL.md` を持つ skill を `~/.codex/skills/...` に symlink し、グローバル用の `codex/AGENTS.md` を `~/.codex/AGENTS.md` に link する
- NixOS: `home/hermes.nix` が同じ skill を `~/.hermes/skills/...` に symlink する
- TPE14: `home/modules/agents/deepseek-harness.nix` が `private/` を含む共有スキルを `~/.dsh/skills/<name>/` に symlink する。スキルのディレクトリ名は重複しないようにし、新しいスキルを追加したら `sudo nixos-rebuild switch --flake .#tpe14` で反映する
- NixOS: `home/common.nix` が `tokf hook install --global --tool codex` を activation で実行する
- Windows: `windows/install.ps1` が相対パスを維持して `~/.codex/skills/...` の symlink を張る
- Windows: `windows/install.ps1` がグローバル用の `codex/AGENTS.md` を `~/.codex/AGENTS.md` に link する
- Windows: `tokf` が PATH にある場合、`windows/install.ps1` が `tokf hook install --global --tool codex` を実行する
- 既存の unmanaged skill が repo 側と同一内容なら、Windows では repo-managed な symlink に置き換える
- `.codex/skills/.system` や他のローカル skill はこの repo では管理しない

dotfiles 固有の AI ルールはルートの `AGENTS.md` に置く。これはリポジトリルートで起動した Codex と Hermes の両方が読む。グローバルに配布する `codex/AGENTS.md` には Codex 向けの全プロジェクト共通ルールだけを書く。

TPE14 の DeepSeek Harness は、このリポジトリのルートの `AGENTS.md` を `~/.dsh/AGENTS.md` に symlink して使う。新しいセッションでは、作業対象のプロジェクトにある `AGENTS.md` も自動で読み込まれる。

public skill を更新したいときは、配布先から直接編集せず、この repo の `agents/skills/public/<skill-name>/` を更新する。

反映後は Codex を再起動する。Hermes では新しいセッションを開始するか、実行中のセッションで `/reload-skills` を実行する。

## Hermes のプロジェクト固有制御

全ユーザー向け Hermes は upstream のパッケージを使い、Kanban/費用制御の Python patch は適用しません。
Nix の Python を Hermes が自己管理・置換しないよう、起動時に管理主体の判定だけを補正します。Hermes のソースは書き換えません。
`nixos-rebuild` は ky0te1 の独自制御に依存しません。共有 skill の配布は従来どおりです。
ky0te1 は同リポジトリの独立した `flake.lock` と `scripts/hermes-ky0te1` を使います。
その予算・反復回数・看板移行手順は ky0te1 の `docs/hermes-resource-controls.md` が正本です。
Hermes の更新は dotfiles と ky0te1 で別々に行います。
