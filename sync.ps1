# sync.ps1 — GitHub에서 Claude 스킬을 동기화한다
# 사용법: PowerShell에서 .\sync.ps1 실행

$REPO_URL = "https://github.com/chomhee/mihihi.git"
$REPO_DIR = "$env:USERPROFILE\claude-skills-repo"

# ── 1. 레포 clone 또는 pull ──────────────────────────────────────────────

if (Test-Path "$REPO_DIR\.git") {
    Write-Host ">> 레포 업데이트 중..."
    git -C $REPO_DIR pull
} else {
    Write-Host ">> 레포 처음 받는 중..."
    git clone $REPO_URL $REPO_DIR
}

# ── 2. Claude 스킬 폴더 자동 탐색 ────────────────────────────────────────
# Claude 앱 패키지 경로 아래에서 skill-creator 폴더를 기준으로 skills/ 를 찾는다

$skillsDir = Get-ChildItem "$env:LOCALAPPDATA\Packages\Claude_*\LocalCache\Roaming\Claude\local-agent-mode-sessions\skills-plugin" `
    -Recurse -Directory -Filter "skill-creator" -ErrorAction SilentlyContinue |
    Select-Object -First 1 |
    ForEach-Object { $_.Parent.FullName }

if (-not $skillsDir) {
    Write-Error "Claude 스킬 폴더를 찾을 수 없습니다. Claude 앱이 설치돼 있는지 확인하세요."
    exit 1
}

Write-Host ">> Claude 스킬 폴더: $skillsDir"

# ── 3. 스킬 파일 복사 ────────────────────────────────────────────────────
# 레포 루트의 각 폴더를 스킬로 인식 (SKILL.md가 있는 폴더만)

$skills = Get-ChildItem $REPO_DIR -Directory |
    Where-Object { Test-Path "$($_.FullName)\SKILL.md" }

foreach ($skill in $skills) {
    $dest = Join-Path $skillsDir $skill.Name
    Write-Host ">> 동기화: $($skill.Name)"
    Copy-Item $skill.FullName $dest -Recurse -Force
}

Write-Host ""
Write-Host "✅ 동기화 완료. Claude Code를 재시작하면 스킬이 적용됩니다."
