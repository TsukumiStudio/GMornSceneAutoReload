# GMornSceneAutoReload

## 概要

外部ツールが変更したGodotシーンを、開いているエディタへ自動反映するEditorPlugin。

## 動作環境

- Godot 4.x（4.7で確認）

## 何ができるか

- エディタが非アクティブでも、外部変更されたリソースを取り込む。
- Godotからフォーカスが外れたとき、編集中のシーンを先に保存する。
- `.tscn` の変更を検出すると、保存済みの開いているシーンを自動再読込する。
- 未保存のシーンは再読込せず、編集内容の消失を防ぐ。

## 使い方

1. Godotプロジェクトの `addons/gmorn_scene_auto_reload` へsubmoduleとして追加する。

   ```sh
   git submodule add https://github.com/TsukumiStudio/GMornSceneAutoReload.git addons/gmorn_scene_auto_reload
   ```

2. Godotの「プロジェクト設定 → プラグイン」で `GMornSceneAutoReload` を有効にする。
3. 外部エディタで `.tscn` を変更する。開いている保存済みシーンへ変更が自動反映される。

単体確認は次のコマンドで行う。

```sh
./verify.sh
```

## ライセンス

Unlicense（パブリックドメイン）。


## 外部ツールから再読込を依頼する

手動の場合はエディタの「プロジェクト → ツール → 外部変更を反映」を選ぶ。
外部ツールはプロジェクトの `.godot/editor_refresh.request` に一意のIDを1行で書く。
一時ファイルからの置換で要求を公開し、前の要求が終わってから次を送る。
`.godot/editor_refresh.result` のJSONを読み、`id` が一致する応答を受け取る。
`status` は `updated`、`blocked`、`failed` のいずれか。`message` に結果が入る。
ゲーム実行中や未保存シーンがあるときは、明示更新を保留する。
ヘッドレスのEditorは要求ファイルを消費しない。
