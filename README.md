# PlugLaunch 元件啟動器

共用元件集中管理，程式載入後啟動。

[English](README_EN.md)

## 這是什麼

PlugLaunch 是一個 Windows 免安裝啟動器。把共用元件（.NET 執行環境、UCRT、VC++ 函式庫、Java、Python、FFmpeg 等）集中放在一個 `PlugLaunch` 資料夾裡，每支程式只要一個小設定檔，寫明要載入哪些元件，PlugLaunch 就會把元件加到這次啟動的 PATH、設定好需要的環境變數，然後啟動程式。

- 元件只放一份，多支程式共用，不用每支程式各帶一份 runtime
- 不安裝、不改系統 PATH，環境變數只影響這次啟動的程式
- 全部用相對路徑，整個 portable 資料夾搬到別的磁碟或改名都不用改設定
- 新增元件不用寫腳本：資料夾放進去，名字寫進設定檔即可

## 資料夾佈置

```
portable\
  PlugLaunch\            整套系統集中在這裡
    run.cmd              引擎，不要改
    modules\             選用：特殊模組腳本（一般不用，見「自訂模組」）
    runtimes\            共用元件，一個資料夾一種（也可平放，見下）
      UCRT\
      dotnet8\
      dotnet9\
      vcredist\
  FKeyStudio\            程式資料夾，跟 PlugLaunch 同一層
    FKeyStudio.exe
    FKeyStudio.cmd       設定檔，跟 exe 放一起（.cmd 可見版／.vbs 靜默版擇一）
  ChalkLayer\
    ChalkLayer.exe
    ChalkLayer.cmd       （或 ChalkLayer.vbs 靜默版）
  RootConfig.cmd        另一種放法：設定檔放根目錄（或 RootConfig.vbs 靜默版）
  examples\              設定檔範例（ChalkLayer／FKeyStudio／RootConfig 各有 .cmd／.vbs）
```

元件資料夾有兩種放法，擇一即可，也可以混著放：

- 平放：`PlugLaunch\dotnet8\`
- 分類放：`PlugLaunch\runtimes\dotnet8\`

## 快速開始

1. 把 `PlugLaunch` 資料夾放到你的 portable 根目錄，跟程式資料夾同一層。
2. 把要用的元件放進 `PlugLaunch\` 或 `PlugLaunch\runtimes\`，例如 UCRT 的 DLL 放進 `PlugLaunch\runtimes\UCRT\`。
3. 從 `examples\` 複製一個設定檔到程式資料夾，改名跟程式同名（如 `FKeyStudio.cmd`，或靜默版 `FKeyStudio.vbs`），只改最上面幾行。
4. 執行設定檔，程式就帶著元件啟動了。

## 設定檔

設定檔放在程式資料夾裡，跟 exe 同目錄，有 .cmd 可見版和 .vbs 靜默版兩種（靜默版見下方「靜默啟動」）。以下是 .cmd 版，只改最上面三行，以下不動：

```bat
@echo off
rem Put this file (renamed FKeyStudio.cmd) next to FKeyStudio.exe.
rem MODULES=ucrt auto-loads PlugLaunch\UCRT or
rem PlugLaunch\runtimes\UCRT, whichever exists (flat wins).

rem ===== Edit only these three lines =====
set "APP=FKeyStudio.exe"
set "MODULES=ucrt"
set "ROOT=..\"

rem ===== Do not edit below =====
rem ROOT = relative path from this folder back to the portable root
rem (the folder containing PlugLaunch\). Examples:
rem   app folder next to PlugLaunch\ : ROOT=..\
rem   config in the portable root    : ROOT=.\
rem   app two levels deep            : ROOT=..\..\
if not defined ROOT set "ROOT=..\"
if not "%ROOT:~-1%"=="\" set "ROOT=%ROOT%\"
set "CONFIG_DIR=%~dp0"
call "%~dp0%ROOT%PlugLaunch\run.cmd" %*
```

三行的意思：

- `APP`：要啟動的程式檔名（相對設定檔所在資料夾，子資料夾也可以，如 `APP=bin\App.exe`）
- `MODULES`：要載入的元件名，空白分隔可多個，如 `MODULES=ucrt vcredist`
- `ROOT`：從程式資料夾回到 portable 根目錄（PlugLaunch 所在那層）的相對路徑

`ROOT` 依程式放多深調整：

| 程式位置 | ROOT |
|---|---|
| 程式資料夾跟 PlugLaunch 同層 | `..\` |
| 設定檔放在 portable 根目錄 | `.\` |
| 程式放深兩層（如 `apps\ChalkLayer\`） | `..\..\` |

結尾的反斜線忘了寫也沒關係，以下不動區會自動補上。

注意：不要把變數取名 `PATH`，那是系統的搜尋路徑變數，覆蓋掉會讓程式找不到系統工具和 DLL。模組資料夾名用 `dotnet8` 這種寫法，不要用 `.net8`：開頭是點的資料夾容易被當隱藏檔，排序和壓縮也容易出問題。

工作目錄預設是 exe 所在資料夾；要改的話在設定檔加一行 `set "WORKDIR=某資料夾"`（相對程式資料夾）。

## 自動載入規則

`MODULES` 只寫名字，引擎依序找：

1. `PlugLaunch\modules\<名字>.cmd`（選用自訂腳本，有才跑，取代自動載入）
2. `PlugLaunch\<名字>\`（平放，先找這裡）
3. `PlugLaunch\runtimes\<名字>\`（分類放，沒有平放才找這裡）

找到的資料夾會加到 PATH 最前面（有 `bin\` 子資料夾的話 `bin` 也加）。另外自動偵測：

- 資料夾裡有 `dotnet.exe`：自動設定 `DOTNET_ROOT`（.NET 8、9、10 都適用）
- 資料夾裡有 `bin\java.exe`：自動設定 `JAVA_HOME`

載入順序就是 `MODULES` 的順序；每個模組把自己加到 PATH 最前面，所以後載入的排在 PATH 更前面，有同名 DLL 衝突時把優先的放最後。

同一個名字兩處都有資料夾時，平放的優先，引擎會顯示 `[WARN]` 提醒，避免留著舊副本搞混，建議只留一份。`modules` 和 `runtimes` 是保留名，不能當模組名。

找不到模組、或 dotnet 資料夾裡缺 `dotnet.exe`、UCRT 資料夾裡缺 `ucrtbase.dll` 時，引擎會停下來顯示錯誤和預期路徑，不會默默啟動程式。

## 新增元件

不用寫腳本。以新增 .NET 10 為例，只要兩步：

1. 把 .NET 10 Runtime zip 和 Desktop Runtime zip 解壓合併到 `PlugLaunch\dotnet10\` 或 `PlugLaunch\runtimes\dotnet10\`（擇一）
2. 程式設定檔寫 `set "MODULES=dotnet10"`

Java、Python、Node、Go、PHP、FFmpeg、Git、7-Zip 等同理：資料夾放進去，名字寫進 `MODULES`。

## .NET 注意事項

- 只對 framework-dependent 版有用；self-contained 免安裝版內含 runtime，不需要載入。
- `dotnet8` 這類資料夾要把同版本的「.NET Runtime」zip 和「.NET Desktop Runtime」zip 都解壓進去合併（WinForms/WPF 需要後者），不要用 installer 安裝版。少了 `dotnet.exe` 引擎會直接報錯提醒。
- 一支程式只載入一個 dotnet 模組（`DOTNET_ROOT` 只有一個，同時寫 `dotnet8 dotnet9` 會以後者為準）。
- .NET 8/9/10 不支援 Windows 7，portable runtime 也救不了；.NET 模組是給 Windows 10/11 免安裝載入用的。Win7 能靠 UCRT 模組跑的是 AutoHotkey 這類原生程式。

## 靜默啟動（.vbs 設定檔）

.cmd 設定檔執行時會閃一下主控台視窗，腳本本身無法隱藏（Windows 在第一行執行前就先開視窗）。要完全無聲，改用 .vbs 設定檔：設定直接寫在 .vbs 裡，.vbs 把參數設成環境變數後直接呼叫 `PlugLaunch\run.cmd`，不需要 .cmd 設定檔，也不需要轉換腳本。鏈路是 `ChalkLayer.vbs -> PlugLaunch\run.cmd -> ChalkLayer.exe`。

從 `examples\` 複製 .vbs 範例到程式資料夾，只改最上面四行：

```vbs
' ===== Edit only these four lines =====
APP = "ChalkLayer.exe"
MODULES = "dotnet8"
ROOT = "..\"
HIDE = 1
```

`APP`／`MODULES`／`ROOT` 意思與 .cmd 版相同；`HIDE = 1` 靜默無視窗，`HIDE = 0` 顯示視窗除錯。靜默模式出錯時不會卡住：引擎不 pause、回傳錯誤碼，.vbs 跳出 MsgBox 提示把 HIDE 改 0 看錯誤。模組載入（自動載入與 `modules\` 自訂腳本）與 .cmd 版完全相同，不用改；自訂模組裡不要放 `pause`、`set /p`、`choice` 等互動指令，隱藏視窗會卡住。.vbs 內容保持全 ASCII，不要加中文註解（VBScript 用系統編碼讀，UTF-8 中文會亂碼）。

## 自訂模組

只有元件需要特殊環境變數、自動載入不夠時，才需要寫自訂模組：複製 `PlugLaunch\modules\_template.cmd.txt` 為 `PlugLaunch\modules\<名字>.cmd`，照範本改名字和檢查檔案。有這個檔時它會取代該名字的自動載入。

## 從 plugins\ 舊佈置搬移

1. 把 `PlugLaunch` 資料夾放到 portable 根目錄。
2. 把舊 `plugins\UCRT`、`dotnet8`、`dotnet9`、`vcredist` 的內容搬到 `PlugLaunch\` 底下（平放）或 `PlugLaunch\runtimes\` 底下同名資料夾，擇一，不要兩邊都留。
3. 每支程式設定檔改用新版格式（最上面三行 `APP`、`MODULES`、`ROOT`，以下不動區照範例），`APP` 和 `MODULES` 的值不用變。
4. 確認能跑後，刪掉舊的 `plugins\` 資料夾和舊模組腳本（`ucrt.cmd`、`dotnet8.cmd` 等已不需要，讓自動載入接手）。

## 注意事項

- exe 同目錄的 DLL 優先於 PATH 裡的元件 DLL。程式旁邊若留有舊版同名 DLL，會先被載入，模組看起來像沒生效，把舊檔移走即可。
- `.cmd` 檔案內容全是 ASCII（合法的 UTF-8），不要加 BOM，換行保持 CRLF。repo 裡的 `.gitattributes` 已規定 .cmd 和 .txt 保持 CRLF。
- PATH 和環境變數只改這次啟動，不動系統設定；程式關閉後不留痕跡。

## 版本紀錄

- 1.0.1（2026-12-30）：新增靜默啟動 .vbs 設定檔（設定寫在 .vbs、直接呼叫 run.cmd，HIDE 開關，錯誤跳 MsgBox 不卡住），範例加 ChalkLayer.vbs／FKeyStudio.vbs。
- 1.0.0（2026-12-29）：首次發布。自動載入（平放／分類雙路徑）、dotnet 與 Java 自動偵測、設定檔三行格式（APP／MODULES／ROOT）、中英說明與範例。
