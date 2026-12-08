@echo off
chcp 65001 >nul
cd /d "%~dp0"
title 말로코딩하자 - 이 창을 닫지 마세요

rem ===== 휴대폰에 보일 세션 이름 (바꾸고 싶으면 이 줄만 고치세요) =====
set "SESSION_NAME=말로코딩하자 %USERNAME%"

set "PATH=%PATH%;%USERPROFILE%\.local\bin;%ProgramFiles%\Git\cmd;%ProgramFiles%\GitHub CLI"

echo.
echo  [1/4] 필요한 프로그램 확인 중...
where winget >nul 2>nul
if errorlevel 1 (
  echo  [!] winget 이 없습니다. Microsoft Store 에서 "앱 설치 프로그램"을 업데이트한 뒤 다시 실행하세요.
  pause
  exit /b
)
where git >nul 2>nul
if errorlevel 1 (
  echo      Git 설치 중... ^(1~2분^)
  winget install -e --id Git.Git --silent --accept-package-agreements --accept-source-agreements
)
where gh >nul 2>nul
if errorlevel 1 (
  echo      GitHub CLI 설치 중...
  winget install -e --id GitHub.cli --silent --accept-package-agreements --accept-source-agreements
)
where claude >nul 2>nul
if errorlevel 1 (
  echo      Claude Code 설치 중...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://claude.ai/install.ps1 | iex"
)
for %%P in (git gh claude) do (
  where %%P >nul 2>nul
  if errorlevel 1 (
    echo  [!] %%P 설치가 끝나지 않았습니다. 이 창을 닫고 시작 파일을 한 번 더 실행하세요.
    pause
    exit /b
  )
)

echo  [2/4] Claude 로그인 확인 중...
claude auth status 2>nul | findstr /c:"\"loggedIn\": true" >nul
if errorlevel 1 (
  echo      브라우저가 열리면 회사 Claude 계정으로 로그인하세요.
  call claude auth login
)

echo  [3/4] GitHub 로그인 확인 중...
gh auth status >nul 2>nul
if errorlevel 1 (
  echo      브라우저가 열리면 GitHub 에 로그인하고, 이 창의 8자리 코드를 붙여 넣으세요.
  echo      ^(코드는 자동으로 복사됩니다. 질문이 나오면 Enter^)
  gh auth login --web --clipboard --git-protocol https --hostname github.com
)

echo  [4/4] 휴대폰 연결 시작
echo.
echo  ==========================================================
echo   처음이면: trust 질문에 Yes, Enable Remote Control 에 y
echo   Connected 가 뜨면 스페이스바 -^> QR 코드를 휴대폰 카메라로 찍기
echo   * 이 창을 닫거나 PC를 절전시키면 연결이 끊깁니다.
echo  ==========================================================
echo.

claude remote-control --name "%SESSION_NAME%"
pause
