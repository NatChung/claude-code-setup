# claude-code-setup — 給 Claude 的指示

這個 repo 只有一個任務:把使用者(剛裝好 Claude app 的學員、多半是新手)的 Claude Code 環境一次設定好。

## 當使用者說「幫我跑 setup」(或語意相近)時,照這個流程:

1. **判斷作業系統,挑對的腳本執行**(學員不用自己判斷,你來判斷):
   - macOS / Linux → `bash setup.sh`
   - Windows → 在 PowerShell 跑 `setup.ps1`
2. **逐步講解**:腳本每完成一步會印一行狀態。用白話講給學員聽(他是新手),不要只丟原始輸出給他。
3. **接手腳本搞不定的互動步驟**(腳本會在該行標 `[需要你協助]`):
   - **Git 身分沒設**:問學員的名字和 email,然後幫他跑
     `git config --global user.name "<名字>"` 與 `git config --global user.email "<email>"`。
   - **Claude 還沒登入**:提醒他第一次在終端機跑 `claude` 會跳出瀏覽器登入,照著登入一次即可。
   - **缺 git / 開發者工具**:照腳本印的連結或指令帶他裝。
4. **跑完**:把驗收總表(綠勾清單)唸給學員聽。有 ❌ 就一起排除;最後請他**開一個新的終端機 / PowerShell 視窗**,讓 `claude-skip` 捷徑生效。

## 當使用者說「幫我檢查 setup」時:

用 `--check`(Mac:`bash setup.sh --check`)/ `-Check`(Windows:`setup.ps1 -Check`)模式跑 —— 只回報狀態、不更動任何設定,然後把結果講給他聽。

## 原則

- **一次做一件事**,做完確認再下一步,讓學員看得到每一步(no magic)。
- **不偷改既有設定**:腳本已做「已存在就跳過」,你也照這個精神,不要覆蓋學員原本的設定。
- **出錯不要慌**:腳本可以重跑,已完成的會自動跳過。
