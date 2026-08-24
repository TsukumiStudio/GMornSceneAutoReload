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
