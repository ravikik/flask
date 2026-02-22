#!/usr/bin/env pwsh
# AI Code Review Helper Script for Flask Project
# Usage: .\review-code.ps1 [options]

param(
    [string]$Mode = "summary",  # summary, json, markdown
    [string]$Files = "src/flask/**/*.py",
    [string]$Output = "",
    [switch]$FailOnCritical,
    [switch]$Verbose,
    [string]$Threshold = "70"
)

$ReviewerPath = "C:\Development\AI-CodeReview-Assistant"
$ProjectRoot = $PSScriptRoot

Write-Host "🔍 AI Code Review Assistant - Flask Project" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check if server is running
$serverRunning = Test-NetConnection -ComputerName localhost -Port 5001 -InformationLevel Quiet -WarningAction SilentlyContinue

if (-not $serverRunning) {
    Write-Host "⚠️  Server not running. Starting server..." -ForegroundColor Yellow
    Write-Host "   Run this in a separate terminal: cd $ReviewerPath && npm run dev" -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Press Enter after starting the server"
}

# Build command
$cmd = "npm --prefix `"$ReviewerPath`" run review -- "
$cmd += "--format $Mode "

if ($Threshold) {
    $cmd += "--threshold $Threshold "
}

if ($FailOnCritical) {
    $cmd += "--fail-on-critical "
}

if ($Verbose) {
    $cmd += "--verbose "
}

if ($Output) {
    $cmd += "--output `"$Output`" "
}

# Resolve file paths
$filePattern = Join-Path $ProjectRoot $Files
$cmd += "`"$filePattern`""

Write-Host "📝 Reviewing: $Files" -ForegroundColor Green
Write-Host "📊 Format: $Mode" -ForegroundColor Green
Write-Host ""

# Execute
Invoke-Expression $cmd

$exitCode = $LASTEXITCODE

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan

if ($exitCode -eq 0) {
    Write-Host "✅ Review completed successfully!" -ForegroundColor Green
} else {
    Write-Host "❌ Review found issues (exit code: $exitCode)" -ForegroundColor Red
}

if ($Output) {
    Write-Host "📄 Report saved to: $Output" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "💡 Quick commands:" -ForegroundColor Yellow
Write-Host "   .\review-code.ps1 -Mode summary              # Quick summary" -ForegroundColor Gray
Write-Host "   .\review-code.ps1 -Mode json -Output report.json  # Detailed report" -ForegroundColor Gray
Write-Host "   .\review-code.ps1 -Files 'src/flask/app.py'  # Single file" -ForegroundColor Gray
Write-Host "   .\review-code.ps1 -FailOnCritical -Verbose   # CI/CD mode" -ForegroundColor Gray
Write-Host ""

exit $exitCode
