# cc-advisor

Claude Code のリポジトリ設定を診断して、公式ベストプラクティスを根拠に改善提案するプラグインです。

- 提案には根拠ID（公式ドキュメント・公式ブログ由来の基準）が付きます
- CLAUDE.md の監査（不要な記述の削減・Hook等への移設提案）を行います
- 自分で書いた CLAUDE.md ルールへのコード側の違反も検出します
- 出力は初心者向け：なぜやるのか／優先度／コピペできる設定例／例え話つき
- 「やらない」と決めた提案は記録され、次回から再提案されません

## インストール

```
/plugin marketplace add neko-majin/cc-advisor
/plugin install cc-advisor@neko-majin
```

## 使い方

基準スナップショットを更新する（任意のタイミングで）:

```
/cc-advisor:update-best-practices
```

リポジトリを診断する（対象リポジトリのルートで）:

```
/cc-advisor:suggest-improvements
```

確認をまとめたい場合は `auto` を付けます。

診断結果は `.claude/cc-advisor/` に保存されます（violations-日付.md / proposals-日付.md）。
気に入った提案の番号を伝えると、1件ずつ確認しながら適用します。

## 構成

- `skills/suggest-improvements/` … 診断・提案・適用スキル
- `skills/update-best-practices/` … 基準スナップショットの取得・更新スキル
- `references/cc-best-practices.md` … 同梱の基準スナップショット

## License

MIT
