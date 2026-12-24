# Neovim 快捷鍵速查

在專案目錄執行 `nvim .`，會開啟左側的 Neo-tree 檔案總管。自訂快捷鍵定義在同目錄的 [`default.nix`](./default.nix)。

## 全域快捷鍵

| 按鍵 | 功能 | 適用範圍 |
| --- | --- | --- |
| `Ctrl+B` | 顯示或隱藏側欄，重新開啟時沿用上次的檢視 | 一般模式 |
| `Ctrl+Shift+E` | 聚焦 Neo-tree 的檔案檢視，並定位目前開啟的檔案 | 一般模式 |
| `Ctrl+P` | 用 Telescope 按檔名搜尋並開啟檔案 | 一般模式，搜尋目前工作目錄 |
| `Space a a` | 顯示或隱藏右側的 Codex 終端，隱藏時保留原本的對話 | 一般模式 |

## 系統剪貼簿

| 模式 | `Ctrl+Shift+C` | `Ctrl+Shift+V` |
| --- | --- | --- |
| 一般（Normal） | 複製目前整行 | 在游標後貼上，整行內容會貼到下一行 |
| 插入（Insert） | 複製目前整行，繼續輸入 | 在插入點貼上，整行內容會貼到目前行上方 |
| 視覺（Visual） | 複製選取範圍 | 取代選取範圍，保留剪貼簿內容供再次貼上 |

在 Kitty 中進入 Codex 終端輸入時，這兩組按鍵沿用 Kitty 的複製與貼上功能。

## 在三個窗格之間切換

三個窗格都開啟時，由左到右依序是 **Neo-tree、編輯視窗、Codex 終端**。在一般模式先按 `Ctrl+W`，放開後按 `h` 往左或按 `l` 往右。

| 從哪裡到哪裡 | 按鍵 |
| --- | --- |
| 編輯視窗 → 左側 Neo-tree | `Ctrl+W` → `h` |
| Neo-tree → 編輯視窗 | `Ctrl+W` → `l` |
| 編輯視窗 → 右側 Codex 終端 | `Ctrl+W` → `l`，再按 `i` 開始輸入 |
| Codex 終端 → 編輯視窗 | 正在 Codex 輸入時，先按 `Ctrl+\` → `Ctrl+N` 回到一般模式，再按 `Ctrl+W` → `h` |

左側收起時，可在編輯視窗按 `Ctrl+Shift+E` 打開 Neo-tree 並定位目前檔案。右側收起時，按 `Space a a` 開啟 Codex 終端並直接進入輸入模式。

## Neo-tree 側欄

側欄頂端可點選 `Files`（檔案）、`Open Editors`（已開啟的檔案）和 `Changes`（Git 變更）。

| 按鍵 | 功能 | 適用範圍 |
| --- | --- | --- |
| `Enter`、`→` 或滑鼠雙擊 | 展開或收合資料夾，或開啟檔案 | Neo-tree 側欄 |
| `←` | 收合目錄 | Neo-tree 側欄 |
| `P` | 切換右側檔案預覽，焦點留在側欄 | Neo-tree 側欄 |
| `a` / `A` | 新增檔案／資料夾 | `Files` 檢視 |
| `F2` | 重新命名選取的檔案或資料夾 | `Files` 檢視 |
| `Ctrl+C` / `Ctrl+X` | 複製／剪下選取的檔案或資料夾 | `Files` 檢視 |
| `Ctrl+V` | 在選取的目的資料夾貼上 | `Files` 檢視 |
| `Delete` | 確認後將選取項目移到垃圾桶 | `Files` 檢視 |
| `/` / `H` | 搜尋檔案樹／切換隱藏項目的顯示 | `Files` 檢視 |
| `q` / `?` | 關閉側欄／查看目前檢視的完整快捷鍵 | Neo-tree 側欄 |

## Codex 終端

在專案目錄開啟 Neovim，依序按 `Space`、`a`、`a`，就能在右側啟動 Codex 並直接輸入。終端內先按 `Ctrl+\` 再按 `Ctrl+N` 回到一般模式，接著用 `Space a a` 隱藏。再次開啟會接回同一段對話。

首次登入可在外部終端執行 `codex login`。Codex 修改檔案後，可回到編輯視窗用 `:CodeDiff` 檢視差異。

## 常用指令

| 指令 | 功能 | 適用範圍 |
| --- | --- | --- |
| `:Neotree focus filesystem reveal` | 聚焦側欄並定位目前檔案，也可用來替代 `Ctrl+Shift+E` | 檔案瀏覽 |
| `:Telescope find_files` | 按檔名搜尋並開啟檔案 | 目前工作目錄 |
| `:Telescope live_grep` | 搜尋檔案內容 | 目前工作目錄 |
| `:CodeDiff` | 開啟 Git 變更清單，逐檔檢視差異 | Git 專案 |
| `:CodeDiff --staged` | 檢視已暫存的變更 | Git 專案 |
| `:CodeDiff main HEAD` | 比較本機 `main` 與目前提交的檔案差異 | Git 專案中有本機 `main` 分支時 |
| `:MarkdownPreview` | 在瀏覽器開啟即時預覽，支援互動式 Mermaid 圖和 KaTeX 公式 | Markdown 檔案 |
| `:MarkdownPreviewStop` | 停止瀏覽器預覽 | Markdown 預覽啟動後 |
| `:RenderMarkdown toggle` | 切換 Neovim 內的 Markdown 渲染 | Markdown 檔案 |
| `:checkhealth vim.lsp` | 查看目前的 LSP 狀態，例如 `nil_ls` 是否已連線 | 編輯 `.nix` 時可用來檢查 Nix LSP |

在瀏覽器預覽中，點選 Mermaid 圖右上角的展開按鈕，再用滾輪縮放、拖曳平移。按 `0` 讓圖適應視窗，按 `Esc` 關閉展開檢視。
