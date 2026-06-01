# claude-code-setup

把 Claude Code 環境一次裝好。剛裝好 Claude app、什麼都還沒設定的你,照下面做就好。

## 你只要做一件事

1. 用 **Claude app** 開啟這個資料夾。
2. 在對話框跟 Claude 說:

   > 幫我跑 setup

Claude 會自己判斷你是 Mac 還是 Windows、挑對的腳本、一步一步帶你裝;過程中該你做的它會問你。你**不用**自己分辨系統、也**不用記任何指令**。

## setup 會幫你做什麼

- 安裝 **Claude Code CLI**(讓你能在終端機直接用 `claude`)
- 設定 **`claude-skip`** 捷徑(= `claude --dangerously-skip-permissions`,跳過每次的權限確認)
- 檢查 **Git / GitHub** 身分有沒有設好
- 安裝 **superpowers** plugin(這樣才有 `/brainstorming` 這些技能可以用)
- 最後做一次**驗收**,確認每一項都通了

## 開始之前

- 你需要一個**付費的 Claude 方案**(Pro / Max / Team / Enterprise)。免費的 Claude.ai 方案不能用 Claude Code。
- 第一次在終端機跑 `claude` 時,它會開瀏覽器要你登入一次,照著點就好。

## 想再確認一次 / 出錯了怎麼辦

- 想重新檢查狀態:跟 Claude 說「**幫我檢查 setup**」(只檢查、不會改東西)。
- 跑到一半斷掉、或某項失敗:直接再說一次「**幫我跑 setup**」。已完成的會自動跳過,只補沒做完的。

## 想自己看它做了什麼?

所有動作都在 [`setup.sh`](setup.sh)(Mac / Linux)和 [`setup.ps1`](setup.ps1)(Windows)裡,沒有藏東西 —— 打開來看就懂。這就是重點:**環境設定不是魔法,每一步你都看得到。**
