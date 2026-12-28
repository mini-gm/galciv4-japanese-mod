# Galactic Civilizations IV 日本語化MOD（引き継ぎ版）

SF宇宙4Xゲーム『Galactic Civilizations IV』（Steam版）の非公式日本語化MODです。

MIROKU氏が作成・公開していた日本語化MOD（2026/7/24 v4.0ベータ版）を、氏が再配布・改変を自由とされたことを受けて引き継ぎ、更新しているものです。訳語や文体は原作版を受け継いでいます。

- 原作版の紹介記事（MIROKU氏）: https://note.com/miroku_t/n/n6ab2fabd23a2
- 引き継ぎ版の作者: mini（note: https://note.com/mini_mini3655 ）

この版についての質問や不具合の報告は、MIROKU氏ではなく、この GitHub の Issues か note のコメントにお寄せください。

## ダウンロード

[Releases](../../releases/latest) から `GalCiv4_JapaneseMOD_v<バージョン>.zip` をダウンロードしてください。

## 特徴

- MIROKU氏版をそのまま土台にし、訳語と文体を受け継いでいます。
- 原作版で英語のままだった v4.0 以降の追加分（政党イベント、上院法案、連邦・帝国・寡頭制・テクノクラシー、DLC「連邦と帝国」、ギャラクタペディアなど 2,344 件）を翻訳しました。
- 壊れていたタグ、古い訳、表記ゆれを直しました。
- ダブルクリックで導入・解除できるスクリプトを同梱しています。
- タイトル画面の下にある旗のアイコンの説明に、日本語化MODのバージョンが出ます。
- 固有名詞や用語は『Galactic Civilizations III』日本語化MOD（[mini-gm/galciv3-japanese-mod](https://github.com/mini-gm/galciv3-japanese-mod)）とそろえています。

## 必要なもの

- Steam版 Galactic Civilizations IV（2026年11月19日配信のアップデート時点のテキストに対応）
- Windows 10 / 11（導入スクリプトは Windows 標準の PowerShell で動きます）

## 導入方法

1. zip をすべて展開します（zip の中から直接実行しないでください）。
2. ゲームを終了した状態で `日本語化を導入.bat` をダブルクリックします。
   「Windows によって PC が保護されました」と出たら「詳細情報」→「実行」を押します。
3. 確認が出たら `Y` を入力して Enter を押します。
4. ゲームを起動します。タイトル画面の下にある旗のアイコンにカーソルを合わせ、「日本語化MOD v<バージョン>」と出れば反映されています（左下の「Ver」はゲーム本体のバージョンです）。

新しい版に更新するときも同じ手順で上書きできます。元に戻すときは `日本語化を解除.bat` を使います。
手動で導入する方法は [はじめにお読みください.txt](はじめにお読みください.txt) を参照してください。

## 導入スクリプトが行うこと

- ゲームの `Data\Japanese` に日本語化ファイルをコピーします。初回だけ、元のファイルを `<ゲームフォルダ>\_JapaneseMod` に退避します。
- `ドキュメント\My Games\GalCiv4\Factions\FlavorText` の中身を `ドキュメント\My Games\GalCiv4\_JapaneseMod_Backup` に退避します（古いファイルが残っていると、カスタム文明の説明文などが英語のままになるため）。
- ゲームの表示言語を日本語に設定します（`Prefs.ini`）。

## 構成

```
日本語化を導入.bat / 日本語化を解除.bat   導入・解除の起動用
install.ps1                                導入スクリプト本体 (PowerShell)
はじめにお読みください.txt                利用者向けの説明
更新履歴.txt                               更新履歴
Japanese/                                  日本語化ファイル (Data\Japanese に入るもの)
```

## 注意

- 引き継ぎ版で新しく訳した部分（v4.0 以降の追加分）の翻訳と校正には AI を利用しています。誤訳や不自然な訳を見つけたら Issues か note のコメントでお知らせください。
- v4.0 以降の追加分は、ゲーム画面での表示確認（改行位置など）がまだ十分ではありません。DLC 部分は未所持のため画面では確認できていません。
- 文明・リーダー・種族・艦船などの名前は、新しく始めたゲームにだけ反映されます。
- 本MODは非公式のファンメイドです。Stardock Entertainment とは関係ありません。利用は自己責任でお願いします。

## ライセンス・クレジット

- Galactic Civilizations IV の著作権は Stardock Entertainment に帰属します。
- 原作: MIROKU（https://note.com/miroku_t）
- 再配布・改変は、MIROKU氏の方針にならって自由です。公開する場合は、直リンクではなくご自身でアップロードしてください。
