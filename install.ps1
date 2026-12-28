# Galactic Civilizations IV 日本語化MOD 導入・解除スクリプト
#
# 「日本語化を導入.bat」「日本語化を解除.bat」から呼ばれる。直接実行する場合:
#   powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1 [-Uninstall] [-GamePath <フォルダ>] [-Yes]
#
# 導入時にすること
#   1. ゲームの Data\Japanese を初回だけ <ゲームフォルダ>\_JapaneseMod\original に退避する
#   2. MOD の Japanese フォルダを Data\Japanese に上書きコピーする
#   3. ドキュメント\My Games\GalCiv4\Factions\FlavorText の中身を退避して空にする
#   4. Prefs.ini の InstallLanguage を Japanese にする（元の値は記録しておく）
# 解除時は 1 と 4 を元に戻し、3 をもう一度行う。

param(
    [switch]$Uninstall,
    [string]$GamePath,
    [switch]$Yes,
    # テスト用: ドキュメントフォルダの場所を差し替える
    [string]$DocumentsPath
)

$ErrorActionPreference = 'Stop'
$ModVersion = '2026.12.28'
$GameDirName = 'Galactic Civilizations IV'
$GameExe = 'GalCiv4.exe'
$PackageDir = $PSScriptRoot
$ModSource = Join-Path $PackageDir 'Japanese'
$Stamp = Get-Date -Format 'yyyyMMdd_HHmmss'

function Say([string]$Message, [string]$Color = 'Gray') { Write-Host $Message -ForegroundColor $Color }
function Fail([string]$Message) { Say ''; Say "エラー: $Message" 'Red'; exit 1 }

function Test-GameDir([string]$Dir) {
    return $Dir -and (Test-Path -LiteralPath (Join-Path $Dir $GameExe)) -and (Test-Path -LiteralPath (Join-Path $Dir 'Data'))
}

function Find-GameDir {
    if ($GamePath) {
        if (Test-GameDir $GamePath) { return (Resolve-Path -LiteralPath $GamePath).Path }
        Fail "指定されたフォルダに $GameExe が見つかりません: $GamePath"
    }
    $steamRoots = @()
    foreach ($key in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam') {
        $p = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
        if ($p.SteamPath) { $steamRoots += $p.SteamPath }
        if ($p.InstallPath) { $steamRoots += $p.InstallPath }
    }
    $steamRoots += "${env:ProgramFiles(x86)}\Steam"
    $libraries = @()
    foreach ($root in $steamRoots | Select-Object -Unique) {
        $root = $root -replace '/', '\'
        $libraries += $root
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            foreach ($m in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw), '"path"\s+"([^"]+)"')) {
                $libraries += ($m.Groups[1].Value -replace '\\\\', '\')
            }
        }
    }
    foreach ($lib in $libraries | Select-Object -Unique) {
        $dir = Join-Path $lib "steamapps\common\$GameDirName"
        if (Test-GameDir $dir) { return $dir }
    }
    Say 'ゲームのフォルダを自動で見つけられませんでした。' 'Yellow'
    Say "「$GameExe」があるフォルダの場所を入力してください（例: D:\SteamLibrary\steamapps\common\$GameDirName）"
    $answer = (Read-Host 'フォルダ').Trim('"', ' ')
    if (Test-GameDir $answer) { return (Resolve-Path -LiteralPath $answer).Path }
    Fail "そのフォルダに $GameExe が見つかりません: $answer"
}

function Confirm-Continue([string]$Question) {
    if ($Yes) { return }
    $answer = Read-Host "$Question (Y/N)"
    if ($answer -notmatch '^[yYｙＹ]') { Say '中止しました。何も変更していません。' 'Yellow'; exit 0 }
}

# Prefs.ini の [Interface] InstallLanguage を読み書きする。ほかのバイトは一切変えない。
function Get-PrefsLanguage([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::GetEncoding(28591))
    $m = [regex]::Match($text, '(?m)^InstallLanguage=([^\r\n]*)')
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}
function Set-PrefsLanguage([string]$Path, [string]$Language) {
    $latin1 = [Text.Encoding]::GetEncoding(28591)
    $text = [IO.File]::ReadAllText($Path, $latin1)
    $text = [regex]::Replace($text, '(?m)^InstallLanguage=[^\r\n]*', "InstallLanguage=$Language")
    [IO.File]::WriteAllText($Path, $text, $latin1)
}

# FlavorText の中身を退避して空にする（ゲームが選んだ言語で作り直す）
function Clear-FlavorText([string]$GalCivDocs) {
    $flavor = Join-Path $GalCivDocs 'Factions\FlavorText'
    if (-not (Test-Path -LiteralPath $flavor)) { return }
    $items = @(Get-ChildItem -LiteralPath $flavor -Force)
    if ($items.Count -eq 0) { Say '  FlavorText フォルダはすでに空です。'; return }
    $dest = Join-Path $GalCivDocs "_JapaneseMod_Backup\FlavorText_$Stamp"
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    foreach ($item in $items) { Move-Item -LiteralPath $item.FullName -Destination $dest }
    Say "  FlavorText の中身 $($items.Count) 件を退避しました: $dest"
}

# ---------------------------------------------------------------------------

if ($ModVersion -like '__*') { $ModVersion = '(開発版)' }
$mode = if ($Uninstall) { '解除' } else { '導入' }
Say ''
Say "Galactic Civilizations IV 日本語化MOD v$ModVersion の$mode" 'Cyan'
Say ''

if (Get-Process -Name ($GameExe -replace '\.exe$', '') -ErrorAction SilentlyContinue) {
    Fail 'ゲームが起動しています。ゲームを終了してから、もう一度実行してください。'
}
if (-not $Uninstall -and -not (Test-Path -LiteralPath (Join-Path $ModSource 'Text'))) {
    Fail "MOD のファイルが見つかりません: $ModSource`nzip をすべて展開してから実行してください（zip の中から直接実行すると失敗します）。"
}

$gameDir = Find-GameDir
$target = Join-Path $gameDir 'Data\Japanese'
$stateDir = Join-Path $gameDir '_JapaneseMod'
$originalDir = Join-Path $stateDir 'original'
if (-not $DocumentsPath) { $DocumentsPath = [Environment]::GetFolderPath('MyDocuments') }
$galCivDocs = Join-Path $DocumentsPath 'My Games\GalCiv4'
$prefs = Join-Path $galCivDocs 'Prefs.ini'

Say "ゲームのフォルダ: $gameDir"
$installedFile = Join-Path $stateDir 'installed.txt'
if (Test-Path -LiteralPath $installedFile) {
    Say "導入済みのバージョン: $((Get-Content -LiteralPath $installedFile -Encoding UTF8 | Select-Object -First 1))"
}
Say ''

if (-not $Uninstall) {
    Say 'これから次のことを行います。' 'White'
    Say "  - ゲームの Data\Japanese フォルダに日本語化ファイルを上書きコピー（初回は元のファイルを退避）"
    Say "  - ドキュメント\My Games\GalCiv4\Factions\FlavorText の中身を退避"
    Say "  - ゲームの表示言語を日本語に設定（Prefs.ini）"
    Confirm-Continue '続行しますか？'
    Say ''

    if (-not (Test-Path -LiteralPath $originalDir)) {
        New-Item -ItemType Directory -Path $originalDir -Force | Out-Null
        if (Test-Path -LiteralPath $target) {
            Copy-Item -LiteralPath $target -Destination (Join-Path $originalDir 'Japanese') -Recurse
            Say "  元の Data\Japanese を退避しました: $originalDir"
        } else {
            New-Item -ItemType File -Path (Join-Path $originalDir 'no_japanese_folder') | Out-Null
        }
        $lang = Get-PrefsLanguage $prefs
        if ($null -ne $lang) {
            [IO.File]::WriteAllText((Join-Path $originalDir 'InstallLanguage.txt'), $lang)
        }
    }

    New-Item -ItemType Directory -Path $target -Force | Out-Null
    Copy-Item -Path (Join-Path $ModSource '*') -Destination $target -Recurse -Force
    $count = @(Get-ChildItem -LiteralPath $ModSource -Recurse -File).Count
    Say "  日本語化ファイル $count 件をコピーしました。"

    Clear-FlavorText $galCivDocs

    $lang = Get-PrefsLanguage $prefs
    if ($null -eq $lang) {
        Say '  Prefs.ini が見つからないため、言語は設定していません。' 'Yellow'
        Say '  ゲームのタイトル画面で Language から Japanese を選び、ゲームを再起動してください。' 'Yellow'
    } elseif ($lang -ne 'Japanese') {
        Set-PrefsLanguage $prefs 'Japanese'
        Say "  表示言語を $lang から Japanese に変更しました。"
    } else {
        Say '  表示言語はすでに Japanese です。'
    }

    [IO.File]::WriteAllText($installedFile, "v$ModVersion`r`n$(Get-Date -Format 'yyyy-MM-dd HH:mm')`r`n", (New-Object Text.UTF8Encoding $false))
    Say ''
    Say "導入が終わりました（v$ModVersion）。ゲームを起動してください。" 'Green'
    Say 'タイトル画面の下にある旗のアイコンにカーソルを合わせ、「日本語化MOD v…」と出れば反映されています。'
    Say '文明や艦船の名前などは、新しく始めたゲームにだけ反映されます。'
} else {
    if (-not (Test-Path -LiteralPath $originalDir)) {
        Fail "このスクリプトで導入した記録がありません（$stateDir）。`n手動で導入した場合は、Steam でゲームを右クリック →「プロパティ」→「インストール済みファイル」→「ゲームファイルの整合性を確認」で元に戻せます。"
    }
    Say 'これから次のことを行います。' 'White'
    Say '  - ゲームの Data\Japanese フォルダを、導入前の状態に戻す'
    Say '  - ドキュメント\My Games\GalCiv4\Factions\FlavorText の中身を退避'
    Say '  - ゲームの表示言語を導入前の設定に戻す（Prefs.ini）'
    Confirm-Continue '続行しますか？'
    Say ''

    if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
    $savedJapanese = Join-Path $originalDir 'Japanese'
    if (Test-Path -LiteralPath $savedJapanese) {
        Copy-Item -LiteralPath $savedJapanese -Destination $target -Recurse
        Say '  Data\Japanese を導入前の状態に戻しました。'
    } else {
        Say '  Data\Japanese を削除しました（導入前はありませんでした）。'
    }

    Clear-FlavorText $galCivDocs

    $savedLang = Join-Path $originalDir 'InstallLanguage.txt'
    if ((Test-Path -LiteralPath $savedLang) -and ($null -ne (Get-PrefsLanguage $prefs))) {
        $lang = [IO.File]::ReadAllText($savedLang).Trim()
        Set-PrefsLanguage $prefs $lang
        Say "  表示言語を $lang に戻しました。"
    }

    Remove-Item -LiteralPath $stateDir -Recurse -Force
    Say ''
    Say '解除が終わりました。' 'Green'
    Say '表示がおかしい場合は、Steam の「ゲームファイルの整合性を確認」を実行してください。'
}
