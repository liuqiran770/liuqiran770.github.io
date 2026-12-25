# 一键发布：用 Franklin 构建站点，再把 __site 推到 gh-pages 分支
#
# 用法（在项目目录下）：
#   .\publish.ps1                      # 用已保存的 Git 凭据推送
#   .\publish.ps1 -Token ghp_xxxxxx    # 直接给一个 Personal Access Token
#
# 说明：站点是「用户主页型 Pages」，发布地址 https://liuqiran770.github.io/
#       源码在 main，发布物在 gh-pages，Pages 从 gh-pages 分支读取。

param(
    [string]$Token = $env:GH_TOKEN,
    [string]$Repo = "https://github.com/liuqiran770/liuqiran770.github.io.git",
    [string]$Julia = "D:\Julia-1.13.3\bin\julia.exe",
    [string]$JuliaEnv = "$env:USERPROFILE\.julia\environments\franklin"
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot

# 找 git（PATH 里没有时退回默认安装路径）
$gitExe = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $gitExe) {
    foreach ($p in @("C:\Program Files\Git\cmd\git.exe", "C:\Program Files (x86)\Git\cmd\git.exe")) {
        if (Test-Path $p) { $gitExe = $p; break }
    }
}
if (-not $gitExe) { throw "找不到 git.exe，请先安装 Git 或把 git 加进 PATH" }

Write-Host "==> 构建站点"
Push-Location $root
& $Julia --project="$JuliaEnv" -e "using Franklin; Franklin.optimize(prerender = false, minify = false)"
Pop-Location

$site = Join-Path $root "__site"
if (-not (Test-Path (Join-Path $site "index.html"))) {
    throw "构建失败：__site/index.html 不存在"
}

Write-Host "==> 准备发布目录"
$stage = Join-Path $env:TEMP "franklin-gh-pages"
if (Test-Path $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage | Out-Null
Copy-Item -Path (Join-Path $site "*") -Destination $stage -Recurse -Force
New-Item -ItemType File -Path (Join-Path $stage ".nojekyll") -Force | Out-Null

Write-Host "==> 提交并推送 gh-pages"
Push-Location $stage
try {
    & $gitExe init -q -b gh-pages
    & $gitExe config user.name "刘启然"
    & $gitExe config user.email "liuqiran770@users.noreply.github.com"
    & $gitExe add -A
    & $gitExe commit -q -m "构建产物：$(Get-Date -Format 'yyyy-MM-dd HH:mm')"

    if ($Token) {
        $b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("x-access-token:$Token"))
        & $gitExe -c "http.extraheader=AUTHORIZATION: basic $b64" push "$Repo" "HEAD:gh-pages" --force
    }
    else {
        git push "$Repo" "HEAD:gh-pages" --force
    }
    Write-Host "==> 完成，稍等 1~2 分钟 Pages 构建：https://liuqiran770.github.io/"
}
finally {
    Pop-Location
}
