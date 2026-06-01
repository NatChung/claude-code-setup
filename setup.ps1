# claude-code-setup — Windows (PowerShell)
# 由 Claude app 裡的 Claude Code 驅動執行。每一步先偵測「已完成?」,完成就跳過 → 可安全重跑。
# 用法:
#   powershell -ExecutionPolicy Bypass -File setup.ps1           # 實際安裝 / 設定
#   powershell -ExecutionPolicy Bypass -File setup.ps1 -Check    # 只檢查狀態,不更動任何東西

param([switch]$Check)

$script:Results = @()
function Ok($m)   { $script:Results += "✅ $m";                Write-Host "✅ $m" }
function Skip($m) { $script:Results += "✅ $m（已完成,跳過）"; Write-Host "✅ $m（已完成,跳過）" }
function Need($m) { $script:Results += "⚠️ [需要你協助] $m";   Write-Host "⚠️ [需要你協助] $m" }
function Fail($m) { $script:Results += "❌ $m";                Write-Host "❌ $m" }

function Test-Claude { [bool](Get-Command claude -ErrorAction SilentlyContinue) }

Write-Host "── claude-code-setup（Windows）──"
if ($Check) { Write-Host "（-Check:只檢查、不會改東西）" }
Write-Host ""

# 1) Claude Code CLI ------------------------------------------------------------
if (Test-Claude) {
  $v = (claude --version 2>$null | Select-Object -First 1)
  Skip "Claude Code CLI 已安裝（$v）"
} elseif ($Check) {
  Need "Claude Code CLI 還沒裝（跑正式 setup 會自動安裝）"
} else {
  Write-Host "→ 安裝 Claude Code CLI..."
  try {
    Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
    $env:PATH = "$env:USERPROFILE\.local\bin;$env:PATH"   # 同一次執行就抓得到 claude
    if (Test-Claude) { Ok "Claude Code CLI 安裝完成" }
    else { Need "CLI 裝好了,但這個視窗還抓不到;開新的 PowerShell 視窗後 claude 就能用" }
  } catch {
    Fail "Claude Code CLI 安裝失敗(檢查網路後再跑一次)"
  }
}

# 2) claude-skip 捷徑(PowerShell 用 function,不是 alias)----------------------
$skipFn = 'function claude-skip { claude --dangerously-skip-permissions @args }'
if ((Test-Path $PROFILE) -and (Select-String -Path $PROFILE -Pattern 'function claude-skip' -Quiet)) {
  Skip "claude-skip 捷徑已設定（$PROFILE）"
} elseif ($Check) {
  Need "claude-skip 捷徑還沒設（跑正式 setup 會加到 $PROFILE）"
} else {
  if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
  Add-Content -Path $PROFILE -Value "`n# Claude Code: 跳過每次權限確認的捷徑`n$skipFn"
  Ok "claude-skip 捷徑已加到 $PROFILE（開新 PowerShell 後生效）"
}

# 3) Git / GitHub 身分 ----------------------------------------------------------
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Need "還沒有 git;請到 https://git-scm.com/downloads/win 安裝 Git for Windows"
} else {
  $gn = (git config --global user.name)
  $ge = (git config --global user.email)
  if ($gn -and $ge) {
    Skip "Git 身分已設（$gn <$ge>）"
  } else {
    Need "Git 身分還沒設(姓名 / email）— 請 Claude 問你後幫你設定"
  }
}

# 4) superpowers plugin（/brainstorming 等技能的來源）---------------------------
$hasSP = $false
if (Test-Claude) { $hasSP = ((claude plugin list 2>$null | Out-String) -match 'superpowers') }
if ($hasSP) {
  Skip "superpowers plugin 已安裝（/brainstorming 等技能可用）"
} elseif ($Check) {
  Need "superpowers plugin 還沒裝（跑正式 setup 會自動安裝）"
} elseif (-not (Test-Claude)) {
  Need "要先裝好 Claude Code CLI 才能裝 plugin;開新 PowerShell 再跑一次 setup"
} else {
  Write-Host "→ 安裝 superpowers plugin..."
  claude plugin marketplace add anthropics/claude-plugins-official *> $null
  claude plugin install superpowers@claude-plugins-official *> $null
  if ($LASTEXITCODE -eq 0) {
    Ok "superpowers plugin 安裝完成（重開 Claude 後 /brainstorming 就會出現）"
  } else {
    Fail "superpowers plugin 安裝失敗(稍後再跑一次,或請 Claude 協助)"
  }
}

# 驗收 --------------------------------------------------------------------------
Write-Host ""
Write-Host "── 驗收 ──"
foreach ($r in $script:Results) { Write-Host "  $r" }
Write-Host ""
Write-Host "下一步:開一個新的 PowerShell 視窗,讓 claude-skip 捷徑生效。"
