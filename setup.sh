#!/usr/bin/env bash
# claude-code-setup — macOS / Linux
# 由 Claude app 裡的 Claude Code 驅動執行。每一步先偵測「已完成?」,完成就跳過 → 可安全重跑。
# 用法:
#   bash setup.sh           # 實際安裝 / 設定
#   bash setup.sh --check    # 只檢查狀態,不更動任何東西

set -uo pipefail

CHECK_ONLY=0
[ "${1:-}" = "--check" ] && CHECK_ONLY=1

RESULTS=()
ok()   { RESULTS+=("✅ $1"); echo "✅ $1"; }
skip() { RESULTS+=("✅ $1(已完成,跳過)"); echo "✅ $1(已完成,跳過)"; }
need() { RESULTS+=("⚠️  [需要你協助] $1"); echo "⚠️  [需要你協助] $1"; }
fail() { RESULTS+=("❌ $1"); echo "❌ $1"; }

# 學員互動 shell 的設定檔(預設 macOS = zsh)
SHELL_RC="$HOME/.zshrc"
case "${SHELL##*/}" in
  bash) SHELL_RC="$HOME/.bashrc"; [ -f "$HOME/.bash_profile" ] && SHELL_RC="$HOME/.bash_profile" ;;
esac

echo "── claude-code-setup(Mac / Linux)──"
[ "$CHECK_ONLY" = 1 ] && echo "(--check:只檢查、不會改東西)"
echo

# 1) Claude Code CLI ------------------------------------------------------------
if command -v claude >/dev/null 2>&1; then
  skip "Claude Code CLI 已安裝（$(claude --version 2>/dev/null | head -1)）"
elif [ "$CHECK_ONLY" = 1 ]; then
  need "Claude Code CLI 還沒裝（跑正式 setup 會自動安裝）"
else
  echo "→ 安裝 Claude Code CLI..."
  if curl -fsSL https://claude.ai/install.sh | bash; then
    export PATH="$HOME/.local/bin:$PATH"   # 讓後面的步驟在同一次執行就抓得到 claude
    if command -v claude >/dev/null 2>&1; then
      ok "Claude Code CLI 安裝完成"
    else
      need "CLI 裝好了,但這個視窗還抓不到;開新終端機後 claude 就能用"
    fi
  else
    fail "Claude Code CLI 安裝失敗(檢查網路後再跑一次)"
  fi
fi

# 2) claude-skip 捷徑 -----------------------------------------------------------
ALIAS_LINE="alias claude-skip='claude --dangerously-skip-permissions'"
if [ -f "$SHELL_RC" ] && grep -qF "alias claude-skip=" "$SHELL_RC"; then
  skip "claude-skip 捷徑已設定（${SHELL_RC}）"
elif [ "$CHECK_ONLY" = 1 ]; then
  need "claude-skip 捷徑還沒設（跑正式 setup 會加到 ${SHELL_RC}）"
else
  printf '\n# Claude Code: 跳過每次權限確認的捷徑\n%s\n' "$ALIAS_LINE" >> "$SHELL_RC"
  ok "claude-skip 捷徑已加到 ${SHELL_RC}（開新終端機後生效）"
fi

# 3) Git / GitHub 身分 ----------------------------------------------------------
if ! command -v git >/dev/null 2>&1; then
  need "還沒有 git;Mac 請在終端機跑 xcode-select --install 安裝開發者工具"
else
  GN="$(git config --global user.name 2>/dev/null || true)"
  GE="$(git config --global user.email 2>/dev/null || true)"
  if [ -n "$GN" ] && [ -n "$GE" ]; then
    skip "Git 身分已設（$GN <$GE>）"
  else
    need "Git 身分還沒設(姓名 / email）— 請 Claude 問你後幫你設定"
  fi
fi

# 4) superpowers plugin（/brainstorming 等技能的來源）---------------------------
if command -v claude >/dev/null 2>&1 && claude plugin list 2>/dev/null | grep -q "superpowers"; then
  skip "superpowers plugin 已安裝（/brainstorming 等技能可用）"
elif [ "$CHECK_ONLY" = 1 ]; then
  need "superpowers plugin 還沒裝（跑正式 setup 會自動安裝）"
elif ! command -v claude >/dev/null 2>&1; then
  need "要先裝好 Claude Code CLI 才能裝 plugin;開新終端機再跑一次 setup"
else
  echo "→ 安裝 superpowers plugin..."
  claude plugin marketplace add anthropics/claude-plugins-official >/dev/null 2>&1 || true
  if claude plugin install superpowers@claude-plugins-official >/dev/null 2>&1; then
    ok "superpowers plugin 安裝完成（重開 Claude 後 /brainstorming 就會出現）"
  else
    fail "superpowers plugin 安裝失敗(稍後再跑一次,或請 Claude 協助)"
  fi
fi

# 驗收 --------------------------------------------------------------------------
echo
echo "── 驗收 ──"
for r in "${RESULTS[@]}"; do echo "  $r"; done
echo
echo "下一步:開一個新的終端機視窗,讓 claude-skip 捷徑生效。"
