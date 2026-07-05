#!/usr/bin/env bash
# cc-advisor / suggest-improvements: 事実収集スクリプト(読み取り専用・決定的)
#
# 監査対象リポジトリのルートで実行する。標準出力に Markdown のファクトシートを出す。
# 判断・提案は一切含まない(判断は SKILL.md 側で行う)。
#
# 収集項目(このスクリプトが失敗した場合は、以下を手動コマンドで収集する):
#   実行日 / 実行環境の信号(TERM_PROGRAM 等) / CLAUDE_PLUGIN_ROOT /
#   リポジトリ規模(git ls-files または find) / CLAUDE.md の一覧と行数 /
#   .claude/ の内訳(settings, hooks, skills, commands, agents, rules, workflows) /
#   自作 SKILL.md の frontmatter(name/description) / .mcp.json / CI / devcontainer /
#   enabledPlugins と permissions(プロジェクト設定とユーザー設定の両方) /
#   依存関係とスクリプト(package.json 等のマニフェスト) / 言語構成

set -u

echo "# cc-advisor ファクトシート"
echo

echo "## 実行日"
date +%F
echo

echo "## 実行環境(生の信号)"
echo "- TERM_PROGRAM: ${TERM_PROGRAM:-(未設定)}"
# 下のパスに Insiders / Cursor 等が含まれるかで、純正 VS Code かフォークかを判別できる
echo "- VSCODE_GIT_ASKPASS_MAIN: ${VSCODE_GIT_ASKPASS_MAIN:-(未設定)}"
if [ -n "${SSH_CONNECTION:-}" ]; then
  echo "- SSH_CONNECTION: あり(リモート接続の可能性)"
else
  echo "- SSH_CONNECTION: なし"
fi
echo "- WSL_DISTRO_NAME: ${WSL_DISTRO_NAME:-(未設定)}"
echo "- REMOTE_CONTAINERS: ${REMOTE_CONTAINERS:-(未設定)}"
echo "- CODESPACES: ${CODESPACES:-(未設定)}"
echo "- OS: $(uname -s) $(uname -m)"
echo "- CLAUDE_PLUGIN_ROOT: ${CLAUDE_PLUGIN_ROOT:-(未設定)}"
echo "- .vscode/ ディレクトリ: $([ -d .vscode ] && echo あり || echo なし)"
echo

echo "## リポジトリ"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  FILES=$(git ls-files)
  echo "- git 管理: あり(git ls-files を使用)"
else
  FILES=$(find . -type f \
    -not -path '*/node_modules/*' -not -path '*/.git/*' \
    -not -path '*/dist/*' -not -path '*/build/*' -not -path '*/vendor/*' \
    2>/dev/null | sed 's|^\./||')
  echo "- git 管理: なし(find で代替。node_modules / .git / dist / build / vendor は除外)"
fi
COUNT=$(printf '%s\n' "$FILES" | sed '/^$/d' | wc -l | tr -d ' ')
echo "- 対象ファイル数: $COUNT"
echo "- ルート直下(先頭30件): $(ls -1 2>/dev/null | head -30 | tr '\n' ' ')"
echo

echo "## CLAUDE.md の一覧と行数"
CLAUDES=$(printf '%s\n' "$FILES" | grep -E '(^|/)CLAUDE\.md$' || true)
if [ -n "$CLAUDES" ]; then
  while IFS= read -r f; do
    [ -f "$f" ] && echo "- $f: $(wc -l < "$f" | tr -d ' ') 行"
  done <<< "$CLAUDES"
else
  echo "- (見つからず)"
fi
echo

echo "## .claude/ の内訳"
for p in settings.json settings.local.json; do
  if [ -f ".claude/$p" ]; then
    echo "- .claude/$p: あり"
  else
    echo "- .claude/$p: なし"
  fi
done
for d in hooks skills commands agents rules workflows; do
  if [ -d ".claude/$d" ]; then
    n=$(find ".claude/$d" -type f 2>/dev/null | wc -l | tr -d ' ')
    echo "- .claude/$d/: あり($n ファイル)"
  else
    echo "- .claude/$d/: なし"
  fi
done
echo

echo "## 自作 SKILL.md の frontmatter"
SKILLS=$(find .claude/skills -name 'SKILL.md' -type f 2>/dev/null || true)
if [ -n "$SKILLS" ]; then
  while IFS= read -r f; do
    name=$(awk '/^---[[:space:]]*$/{c++; next} c==1 && /^name:/{sub(/^name:[[:space:]]*/,""); print; exit}' "$f")
    desc=$(awk '/^---[[:space:]]*$/{c++; next} c==1 && /^description:/{sub(/^description:[[:space:]]*/,""); print; exit}' "$f")
    echo "- $f"
    echo "  - name: ${name:-(なし)}"
    echo "  - description: ${desc:-(なし)}"
  done <<< "$SKILLS"
else
  echo "- (自作スキルなし)"
fi
echo

echo "## MCP / CI / devcontainer"
echo "- .mcp.json: $([ -f .mcp.json ] && echo あり || echo なし)"
if [ -d .github/workflows ]; then
  echo "- .github/workflows/: あり($(ls -1 .github/workflows 2>/dev/null | tr '\n' ' '))"
else
  echo "- .github/workflows/: なし"
fi
echo "- .gitlab-ci.yml: $([ -f .gitlab-ci.yml ] && echo あり || echo なし)"
if [ -d .devcontainer ] || [ -f .devcontainer.json ]; then
  echo "- devcontainer: あり"
else
  echo "- devcontainer: なし"
fi
echo

echo "## enabledPlugins / permissions(プロジェクトとユーザー設定の両方を確認)"
for f in .claude/settings.json .claude/settings.local.json "$HOME/.claude/settings.json"; do
  if [ -f "$f" ]; then
    echo "### $f"
    if grep -q '"enabledPlugins"' "$f" 2>/dev/null; then
      echo '```json'
      grep -A 30 '"enabledPlugins"' "$f" | sed -n '1,/}/p'
      echo '```'
    else
      echo "- enabledPlugins: 記載なし"
    fi
    if grep -q '"permissions"' "$f" 2>/dev/null; then
      echo "- permissions: 記載あり(内容は本体を読んで確認する)"
    else
      echo "- permissions: 記載なし"
    fi
  else
    echo "### $f — (ファイルなし)"
  fi
done
echo

echo "## プラグイン導入状況とマーケットプレイスカタログ"
# ユーザー単位のプラグイン状態は ~/.claude/plugins/ に保持される
# (known_marketplaces.json / marketplaces/<名前>/ / cache/<マーケットプレイス>/<プラグイン>/<バージョン>/)
PLUGDIR="$HOME/.claude/plugins"
CACHEDIR="${CLAUDE_CODE_PLUGIN_CACHE_DIR:-$PLUGDIR/cache}"
echo "- CLAUDE_CODE_PLUGIN_CACHE_DIR: ${CLAUDE_CODE_PLUGIN_CACHE_DIR:-(未設定)}"
echo "- CLAUDE_CODE_PLUGIN_SEED_DIR: ${CLAUDE_CODE_PLUGIN_SEED_DIR:-(未設定)}"
if [ -d "$PLUGDIR" ] || [ -d "$CACHEDIR" ]; then
  echo "- known_marketplaces.json: $([ -f "$PLUGDIR/known_marketplaces.json" ] && echo あり || echo なし)"
  if [ -d "$CACHEDIR" ]; then
    echo "- 導入済みプラグインのキャッシュ(マーケットプレイス/プラグイン):"
    find "$CACHEDIR" -mindepth 2 -maxdepth 2 -type d 2>/dev/null | sed "s|^$CACHEDIR/||; s|^|  - |" | sort
  else
    echo "- 導入済みプラグインのキャッシュ: なし"
  fi
  FOUND_MJ=0
  for mj in "$PLUGDIR"/marketplaces/*/.claude-plugin/marketplace.json; do
    [ -f "$mj" ] || continue
    FOUND_MJ=1
    mname=$(basename "$(dirname "$(dirname "$mj")")")
    echo "### カタログ: $mname"
    if command -v python3 >/dev/null 2>&1; then
      python3 - "$mj" <<'PYEOF'
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as f:
        data = json.load(f)
    plugins = data.get("plugins", [])
    print(f"- 掲載プラグイン数: {len(plugins)}")
    for p in plugins:
        name = p.get("name", "(名称不明)")
        desc = (p.get("description") or "").replace("\n", " ").strip()
        if len(desc) > 100:
            desc = desc[:100] + "…"
        print(f"  - {name}: {desc}")
except Exception as e:
    print(f"- (読み取り失敗: {e})")
PYEOF
    else
      echo "- (python3 が無いため名前のみの粗い抽出。author 名等が混ざる可能性あり)"
      grep -o '"name"[[:space:]]*:[[:space:]]*"[^"]*"' "$mj" 2>/dev/null | sed 's/.*: *"/  - /; s/"$//' | head -400
    fi
  done
  [ "$FOUND_MJ" -eq 0 ] && echo "- マーケットプレイスのカタログ: 見つからず"
else
  echo "- $PLUGDIR: なし(マーケットプレイス未登録、またはシード環境)"
fi
echo

echo "## 依存関係とスクリプト(マニフェスト)"
# package.json は詳細に(name / scripts / dependencies / devDependencies)。モノレポ考慮で最大10件
PKGS=$(printf '%s\n' "$FILES" | grep -E '(^|/)package\.json$' | head -10)
if [ -n "$PKGS" ]; then
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    echo "### $f"
    if command -v python3 >/dev/null 2>&1; then
      python3 - "$f" <<'PYEOF'
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as fp:
        d = json.load(fp)
    print(f"- name: {d.get('name', '(なし)')}")
    for key in ("scripts", "dependencies", "devDependencies"):
        items = d.get(key) or {}
        print(f"- {key}({len(items)}件):")
        for k, v in list(items.items())[:40]:
            print(f"  - {k}: {v}")
except Exception as e:
    print(f"- (読み取り失敗: {e})")
PYEOF
    else
      echo "- (python3 が無いため生の抜粋・先頭60行)"
      sed -n '1,60p' "$f"
    fi
  done <<< "$PKGS"
else
  echo "- package.json: (見つからず)"
fi
# 他言語のマニフェストは存在確認+依存関連行の短い抜粋
for m in pyproject.toml requirements.txt go.mod Cargo.toml Gemfile pom.xml build.gradle build.gradle.kts; do
  HITS=$(printf '%s\n' "$FILES" | grep -E "(^|/)${m}$" | head -3)
  [ -n "$HITS" ] || continue
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    echo "### $f(抜粋)"
    case "$m" in
      pyproject.toml) sed -n '/^\[project\]/,/^\[/p' "$f" | head -30 ;;
      Cargo.toml)     sed -n '/^\[dependencies\]/,/^\[/p' "$f" | head -30 ;;
      go.mod)         grep -E '^(module|go |require|	)' "$f" | head -30 ;;
      *)              head -30 "$f" ;;
    esac
  done <<< "$HITS"
done
echo

echo "## 言語構成(拡張子の上位12件)"
printf '%s\n' "$FILES" | grep -oE '\.[A-Za-z0-9]+$' | sort | uniq -c | sort -rn | head -12
echo
echo "(ファクトシートここまで。以降の判断は SKILL.md の手順に従う)"
