# Claude Code ベストプラクティス基準スナップショット

## メタ情報
- format_version: 1
- last_updated: 2026-07-05
- 初回作成メモ: ローカル版・プラグイン同梱版のいずれも存在しなかったため、`A1`/`B1` から新規採番して作成した（受領者モード・初回）。
- 重要度ルーブリック(**違反を放置したときの影響**で判定する。基準そのものの有名さや推奨の強さではない):
  - 高: セキュリティ・データ損失・Claude の危険/誤った操作に直結しうる。
    判定質問「この違反が最悪の形で顕在化したとき、コード・データ・秘密情報が壊れる/漏れるか?」
    (例: permissions が過剰、秘密情報が CLAUDE.md に平文、破壊的コマンドを止める仕組みがない)
  - 中: 出力の精度・速度・保守性が継続的に低下する。
    判定質問「壊れはしないが、日々の作業品質・速度・レビュー性がじわじわ下がるか?」
    (例: CLAUDE.md の肥大でコンテキスト浪費、規約が口頭依頼のみで hook 化されていない)
  - 低: 整頓・好みの問題で、放置しても実害がほぼない。
    判定質問「放置した場合の具体的な不利益を1つも挙げられないか?」
    (例: 命名の不統一、あると便利程度の設定の不在)
  - 高と中で迷う場合は「最悪ケースで壊れる/漏れるか」だけで切る(Yes なら高、No なら中)。
- 参照 docs:
  - https://code.claude.com/docs/en/best-practices.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/memory.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/permissions.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/security.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/large-codebases.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/hooks-guide.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/skills.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/code-review.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/costs.md (取得日: 2026-07-05)
  - https://code.claude.com/docs/en/sub-agents.md (取得日: 2026-07-05)
  - (インデックス: https://code.claude.com/docs/llms.txt 取得日: 2026-07-05)
- ブログ等の記事(発見結果):
  - https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more (published: 2026-06-18 / 参考: A1・A6・A8・A10 の裏付けとして併記。独自の監査基準は docs に吸収済み)
  - https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start (published: 2026-05-14 / 採用: B2、参考: A9・A17 の裏付け)
  - https://claude.com/blog/lessons-from-building-claude-code-how-we-use-skills (published: 2026-06-03 / 採用: B1)
  - https://claude.com/blog/using-claude-md-files (published: 2025-11-25 / 参考: A1・A3 の裏付け。docs にほぼ吸収済み)
  - https://claude.com/blog/how-anthropic-teams-use-claude-code (published: 不明 / 除外: 未精読。独自の監査可能基準を抽出していない)
  - https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills (published: 不明 / 除外: 未精読。B1 の一般背景として関連するのみ)
  - resources.anthropic.com / www-cdn.anthropic.com 配下の PDF 各種(例: "Scaling agentic coding across your organization" 等) (published: 不明 / 除外: PDF 未取得。B2 の関連背景)
  - 除外: 非公式ドメインの検索結果(まとめ記事・個人ブログ等)は出典に採用していない。

## A. docs 由来の基準

- A1 (claude-md-brevity) [重要度: 中] CLAUDE.md は簡潔に保つ(目安 200 行未満)。「この行を消したら Claude がミスするか?」を各行に問い、No なら削る。手順書・API ドキュメント・自明な一般論・ファイル逐次解説は入れない。
  判定基準: ルート CLAUDE.md が長大(~200 行超)、あるいは多段手順・チュートリアル・外部ドキュメントの丸写しを含んでいないか。肥大により重要ルールが埋もれていないか。
  出典: https://code.claude.com/docs/en/memory.md, https://code.claude.com/docs/en/best-practices.md, https://code.claude.com/docs/en/costs.md (取得日: 2026-07-05) / 参考: https://claude.com/blog/using-claude-md-files (published: 2025-11-25)
- A2 (claude-md-in-git) [重要度: 中] プロジェクト CLAUDE.md は git にコミットしてチームで共有する。個人用メモは `CLAUDE.local.md` に分け、`.gitignore` に追加する。
  判定基準: CLAUDE.md がバージョン管理下にあるか。個人的な値(サンドボックス URL・個人の好み等)が共有ファイルに混入していないか。`CLAUDE.local.md` を使う場合それが gitignore されているか。
  出典: https://code.claude.com/docs/en/memory.md, https://code.claude.com/docs/en/best-practices.md (取得日: 2026-07-05)
- A3 (no-secrets-in-context) [重要度: 高] 秘密情報(API キー・認証情報・DB接続文字列・トークン)を CLAUDE.md や `.claude/rules/` など毎回ロードされる文脈ファイルに平文で置かない。
  判定基準: CLAUDE.md / CLAUDE.local.md / rules 内に鍵・パスワード・接続文字列らしき文字列が無いか。秘密はenv・シークレットストアに置き、文脈ファイルからは参照しない設計になっているか。
  出典: https://code.claude.com/docs/en/security.md (取得日: 2026-07-05) / 参考: https://claude.com/blog/using-claude-md-files (published: 2025-11-25)
- A4 (permissions-least-privilege) [重要度: 高] permissions は最小権限で構成する。安全と分かっているコマンドだけを `allow` で許可し、危険/破壊的・機密操作は `deny` で止める。設定はバージョン管理で共有し、組織では managed settings で上書き不能ポリシーを敷く。
  判定基準: `.claude/settings.json` の allow/deny が吟味されているか。広すぎる許可や、破壊的コマンドを止める deny の欠如が無いか。チーム共有の設定がコミットされているか。
  出典: https://code.claude.com/docs/en/permissions.md, https://code.claude.com/docs/en/best-practices.md, https://code.claude.com/docs/en/security.md (取得日: 2026-07-05)
- A5 (deny-sensitive-file-reads) [重要度: 高] 機密ファイル(`.env`・鍵・秘密ファイル)には Read の `deny` ルールを付け、Claude が読んで文脈に露出させられないようにする。
  判定基準: `permissions.deny` に `.env` や秘密ファイルの Read パターンがあるか。秘密を含むファイルが無防備に読める状態でないか(deny は gitignore 由来の検索除外とは別に必要)。
  出典: https://code.claude.com/docs/en/permissions.md, https://code.claude.com/docs/en/security.md (取得日: 2026-07-05)
- A6 (hooks-for-deterministic-rules) [重要度: 中] 「毎回必ず起きるべき」動作(編集後の lint/format/テスト、保護パスへの書き込みブロック等)は CLAUDE.md の助言ではなく hooks(`.claude/settings.json`)で決定論的に強制する。CLAUDE.md は助言に過ぎず遵守は保証されない。
  判定基準: 「常に〜」「〜してはならない」系のルールが CLAUDE.md に口頭依頼として残り、hook 化されていないか。編集後チェックや保護パスのガードが hook で担保されているか。
  出典: https://code.claude.com/docs/en/hooks-guide.md, https://code.claude.com/docs/en/best-practices.md, https://code.claude.com/docs/en/memory.md (取得日: 2026-07-05) / 参考: https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more (published: 2026-06-18)
- A7 (verification-loop) [重要度: 中] Claude が自分の作業を検証できる手段(テスト・ビルド・lint・スクリーンショット比較)を用意し、プロンプトや CLAUDE.md で参照させる。無人実行では Stop hook や `/goal` で検証をゲート化する。
  判定基準: リポジトリに実行可能なテスト/ビルド/lint があり、CLAUDE.md がその実行コマンドを Claude に指示しているか。検証手段が無いまま実装だけ進む運用になっていないか。
  出典: https://code.claude.com/docs/en/best-practices.md (取得日: 2026-07-05)
- A8 (skills-for-procedures) [重要度: 中] 多段手順・特定ドメインのワークフローは CLAUDE.md ではなく `.claude/skills/` の SKILL.md に切り出す(オンデマンドで読み込まれ基底コンテキストを膨らませない)。発見用に `name`/`description` を的確に書く。
  判定基準: デプロイ手順・レビューチェックリスト等の手続きが CLAUDE.md に埋め込まれていないか。skill 化されている場合、description が具体的で検索に効く語を含むか。
  出典: https://code.claude.com/docs/en/skills.md, https://code.claude.com/docs/en/memory.md, https://code.claude.com/docs/en/costs.md, https://code.claude.com/docs/en/best-practices.md (取得日: 2026-07-05)
- A9 (monorepo-nested-claude-md) [重要度: 中] モノレポ/大規模ツリーでは、規約を1枚の巨大なルート CLAUDE.md に集中させず、ルート=リポジトリ全体、サブディレクトリ=その領域固有、と階層化する。作業しないパッケージは `claudeMdExcludes` で除外する。
  判定基準: モノレポ構成なのにルート1枚に全規約が集中していないか。パッケージ/サブシステム単位の CLAUDE.md が用意されているか。
  出典: https://code.claude.com/docs/en/large-codebases.md, https://code.claude.com/docs/en/memory.md (取得日: 2026-07-05) / 参考: https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start (published: 2026-05-14)
- A10 (path-scoped-rules) [重要度: 中] 特定のファイル種別/ディレクトリにだけ効く規約は `.claude/rules/` の `paths:` フロントマターでスコープし、関係する作業時のみロードされるようにする(無条件ルールは常時ロードされ CLAUDE.md と同じくトークンを消費する)。
  判定基準: 一部の領域にしか関係しない規約が常時ロードのルール/CLAUDE.md に置かれ、path スコープ化されていないか。
  出典: https://code.claude.com/docs/en/memory.md, https://code.claude.com/docs/en/large-codebases.md (取得日: 2026-07-05)
- A11 (block-generated-vendored-reads) [重要度: 中] チェックインされている生成コード・ベンダーコード・ビルド成果物には Read の `deny` ルールを付け、Claude が無駄に読んで文脈を浪費しないようにする(gitignore 済みパスは検索から既に除外される)。
  判定基準: 生成物/vendored/ビルド出力がコミットされているのに `permissions.deny` の Read ルールで保護されていないか。
  出典: https://code.claude.com/docs/en/large-codebases.md, https://code.claude.com/docs/en/costs.md (取得日: 2026-07-05)
- A12 (code-intelligence-plugin) [重要度: 中] 型付き言語のリポジトリでは code intelligence(LSP)プラグインを導入し(`enabledPlugins` で共有)、シンボル移動・参照検索・編集後のエラー検出をさせる。総当りのファイル読みを減らしトークンを節約できる。
  判定基準: TypeScript/Python/Go/Rust 等の型付きプロジェクトで、code intelligence プラグインが未導入のままファイル読みで探索していないか。
  出典: https://code.claude.com/docs/en/large-codebases.md, https://code.claude.com/docs/en/costs.md, https://code.claude.com/docs/en/best-practices.md (取得日: 2026-07-05)
- A13 (model-selection-cost) [重要度: 中] タスクに応じてモデルを選ぶ。多くのコーディングは Sonnet、複雑な設計判断は Opus、単純なサブエージェントは Haiku を指定してコストを抑える。
  判定基準: 単純なサブエージェント/軽作業に一律 Opus を割り当てるなど、コストに見合わないモデル固定が設定に無いか。
  出典: https://code.claude.com/docs/en/costs.md, https://code.claude.com/docs/en/sub-agents.md (取得日: 2026-07-05)
- A14 (subagent-least-privilege-tools) [重要度: 中] カスタムサブエージェント(`.claude/agents/`)には必要なツールだけを与え、適切なら安価なモデルに回す。調査・高ボリューム処理はサブエージェントに隔離してメインの文脈を汚さない。
  判定基準: `.claude/agents/*.md` の `tools` が無制限になっていないか。軽いタスクに重いモデルを固定していないか。調査系をメイン会話で行い文脈を膨らませていないか。
  出典: https://code.claude.com/docs/en/sub-agents.md, https://code.claude.com/docs/en/best-practices.md (取得日: 2026-07-05)
- A15 (safe-permission-mode-default) [重要度: 高] 既定の権限モードを安全側に保つ。`bypassPermissions` や広い `auto` を通常運用の既定にしない(隔離コンテナ/VM を除く)。組織では `disableBypassPermissionsMode`/`disableAutoMode` を managed settings で固定できる。
  判定基準: `defaultMode` が `bypassPermissions` 等になっていないか。危険モードが隔離環境外で常用されていないか。
  出典: https://code.claude.com/docs/en/permissions.md, https://code.claude.com/docs/en/security.md (取得日: 2026-07-05)
- A16 (trim-unused-mcp) [重要度: 中] 使っていない MCP サーバは無効化し、可能なら MCP より context 効率の良い CLI ツール(`gh`・`aws` 等)を優先する。MCP のツール定義は文脈を圧迫しうる。
  判定基準: 実際には使わない MCP サーバが多数設定されたままになっていないか。GitHub 連携で `gh` を使えるのに未認証 API に頼っていないか。
  出典: https://code.claude.com/docs/en/costs.md, https://code.claude.com/docs/en/best-practices.md (取得日: 2026-07-05)
- A17 (prune-stale-model-workarounds) [重要度: 中] CLAUDE.md / rules / skills を定期的に見直し、古いモデルの制約に対する回避策のように、新しいモデルでは不要または逆効果になった指示を削る。特にメジャーモデルリリース後に見直す。
  判定基準: 明らかに古いモデル向けの回避指示(「一度に1ファイルだけ変更せよ」等)が残っていないか。設定がレビューされず陳腐化していないか。
  出典: https://code.claude.com/docs/en/memory.md, https://code.claude.com/docs/en/large-codebases.md (取得日: 2026-07-05) / 参考: https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start (published: 2026-05-14, 「3〜6か月ごと、あるいはメジャーモデルリリース後」の見直しを推奨)

## B. blog 由来の基準

- B1 (skill-gotchas-section) [重要度: 中] SKILL.md には実際に Claude が踏んだ失敗点をまとめた「Gotchas(落とし穴)」節を設け、運用で新しいエッジケースに当たるたびに追記して育てる。SKILL.md 本体は短く保ち、詳細な参照(API 仕様・テンプレート・例)は `references/`・`assets/` 等に分けて progressive disclosure する。
  判定基準: 既存の SKILL.md が薄く固定的で、既知の落とし穴・失敗モードを捕捉していないか。逆に全部を SKILL.md に詰め込み、参照ファイルへの分割ができていないか。
  出典: https://claude.com/blog/lessons-from-building-claude-code-how-we-use-skills (published: 2026-06-03)
- B2 (org-rollout-ownership) [重要度: 中] 組織/複数チームへ展開する際は、広域ロールアウト前に専任の DRI(小さなプラットフォームチーム)を置き、CLAUDE.md 階層・承認済み skill・必須レビュー等の規約を中央で定める。設定は managed marketplace / プラグインで配布して属人的なばらつきを防ぎ、必要ならセキュリティ・コンプライアンスを含む横断ワーキンググループを作って段階的にアクセスを広げる。
  判定基準: 組織展開の文脈で、Claude Code のセットアップに責任者(DRI)がおらず、各開発者の断片的なローカル設定に依存していないか。共有すべき設定がプラグイン/マーケットプレースで配布されず個々に散在していないか。
  出典: https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start (published: 2026-05-14)
