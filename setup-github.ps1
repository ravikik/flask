#!/usr/bin/env pwsh
# GitHub Integration Setup Script
# Prepares your repository for AI Code Review integration

param(
    [string]$RepoUrl = "",
    [string]$ApiKey = "",
    [switch]$DryRun,
    [switch]$Help
)

function Show-Help {
    Write-Host @"
🤖 AI Code Review - GitHub Integration Setup
============================================

This script prepares your repository for GitHub Actions integration.

Usage:
  .\setup-github.ps1 [options]

Options:
  -RepoUrl <url>     URL of your AI-CodeReview-Assistant repository
  -ApiKey <key>      Your Anthropic API key (optional, can set later)
  -DryRun            Show what would be done without making changes
  -Help              Show this help message

Examples:
  # Interactive setup
  .\setup-github.ps1

  # With parameters
  .\setup-github.ps1 -RepoUrl "https://github.com/myorg/AI-CodeReview-Assistant"

  # Dry run to see changes
  .\setup-github.ps1 -DryRun

Steps this script performs:
  1. Validates .github/workflows directory exists
  2. Checks workflow files are present
  3. Updates repository URLs in workflows
  4. Validates GitHub Actions configuration
  5. Provides next steps for GitHub setup

"@
}

if ($Help) {
    Show-Help
    exit 0
}

Write-Host "🤖 AI Code Review - GitHub Integration Setup" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Check if we're in a git repository
if (-not (Test-Path ".git")) {
    Write-Host "❌ Error: Not in a git repository root" -ForegroundColor Red
    Write-Host "   Please run this script from your repository root directory" -ForegroundColor Yellow
    exit 1
}

# Get repository URL if not provided
if (-not $RepoUrl) {
    Write-Host "📝 Enter the URL of your AI Code Review Assistant repository:" -ForegroundColor Yellow
    Write-Host "   (e.g., https://github.com/your-org/AI-CodeReview-Assistant)" -ForegroundColor Gray
    $RepoUrl = Read-Host "   URL"
}

if (-not $RepoUrl) {
    Write-Host "❌ Repository URL is required" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✅ Configuration:" -ForegroundColor Green
Write-Host "   Repository: $RepoUrl" -ForegroundColor Gray
Write-Host "   Dry Run: $DryRun" -ForegroundColor Gray
Write-Host ""

# Check if workflows exist
$workflowDir = ".github/workflows"
if (-not (Test-Path $workflowDir)) {
    Write-Host "❌ Workflows directory not found: $workflowDir" -ForegroundColor Red
    Write-Host "   Expected to find workflow files created by setup" -ForegroundColor Yellow
    exit 1
}

$workflows = @(
    "$workflowDir/ai-code-review.yml",
    "$workflowDir/code-scanning-sarif.yml"
)

foreach ($workflow in $workflows) {
    if (-not (Test-Path $workflow)) {
        Write-Host "❌ Workflow file not found: $workflow" -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ Found: $workflow" -ForegroundColor Green
}

Write-Host ""
Write-Host "🔧 Updating workflow files..." -ForegroundColor Cyan

# Update repository URLs in workflows
foreach ($workflow in $workflows) {
    Write-Host "   Processing: $workflow" -ForegroundColor Gray
    
    if (-not $DryRun) {
        $content = Get-Content $workflow -Raw
        
        # Replace placeholder with actual repo URL
        $updated = $content -replace 'https://github.com/YOUR-ORG/AI-CodeReview-Assistant\.git', "$RepoUrl.git"
        
        if ($updated -ne $content) {
            Set-Content $workflow -Value $updated -NoNewline
            Write-Host "   ✅ Updated repository URL" -ForegroundColor Green
        } else {
            Write-Host "   ℹ️  No changes needed (already configured or not found)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "   [DRY RUN] Would update repository URL" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "✅ Workflow files configured!" -ForegroundColor Green
Write-Host ""

# Check for secrets
Write-Host "🔑 GitHub Secrets Setup" -ForegroundColor Cyan
Write-Host "   You need to add the following secret to your GitHub repository:" -ForegroundColor Gray
Write-Host ""
Write-Host "   Secret Name:  ANTHROPIC_API_KEY" -ForegroundColor Yellow
if ($ApiKey) {
    Write-Host "   Secret Value: $($ApiKey.Substring(0, 10))..." -ForegroundColor Yellow
} else {
    Write-Host "   Secret Value: <Your Claude API key>" -ForegroundColor Yellow
}
Write-Host ""
Write-Host "   How to add:" -ForegroundColor Gray
Write-Host "   1. Go to your GitHub repository" -ForegroundColor Gray
Write-Host "   2. Settings → Secrets and variables → Actions" -ForegroundColor Gray
Write-Host "   3. Click 'New repository secret'" -ForegroundColor Gray
Write-Host "   4. Name: ANTHROPIC_API_KEY" -ForegroundColor Gray
Write-Host "   5. Value: Your API key from https://console.anthropic.com/" -ForegroundColor Gray
Write-Host ""

# Commit instructions
Write-Host "📤 Next Steps" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Review the workflow files in .github/workflows/" -ForegroundColor Yellow
Write-Host "2. Commit and push the changes:" -ForegroundColor Yellow
Write-Host ""
Write-Host "   git add .github/" -ForegroundColor Gray
Write-Host "   git commit -m 'Add AI Code Review workflows'" -ForegroundColor Gray
Write-Host "   git push origin main" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Add the ANTHROPIC_API_KEY secret (see instructions above)" -ForegroundColor Yellow
Write-Host ""
Write-Host "4. Enable GitHub Actions:" -ForegroundColor Yellow
Write-Host "   Settings → Actions → General → Allow all actions" -ForegroundColor Gray
Write-Host ""
Write-Host "5. (Optional) Enable Code Scanning:" -ForegroundColor Yellow
Write-Host "   Settings → Code security → Enable code scanning" -ForegroundColor Gray
Write-Host ""
Write-Host "6. Test with a pull request!" -ForegroundColor Yellow
Write-Host ""

# Create a summary file
$summary = @"
# AI Code Review - GitHub Integration Summary

Configuration completed on: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

## Configured Files
- .github/workflows/ai-code-review.yml
- .github/workflows/code-scanning-sarif.yml

## Repository
$RepoUrl

## Required GitHub Secrets
- ANTHROPIC_API_KEY: Your Claude API key

## Next Steps
1. ✅ Review workflow files
2. ⏳ Commit and push changes
3. ⏳ Add GitHub secrets
4. ⏳ Enable GitHub Actions
5. ⏳ Test with a PR

## Documentation
- Setup Guide: GITHUB_SETUP_GUIDE.md
- Integration Details: .github/GITHUB_INTEGRATION.md

## Testing
Create a test PR to verify:
1. Workflow runs automatically
2. Bot comments on PR with results
3. Quality gates work as expected

For help, see: GITHUB_SETUP_GUIDE.md
"@

if (-not $DryRun) {
    $summary | Out-File "GITHUB_INTEGRATION_SUMMARY.txt" -Encoding UTF8
    Write-Host "📄 Summary saved to: GITHUB_INTEGRATION_SUMMARY.txt" -ForegroundColor Green
    Write-Host ""
}

Write-Host "✨ Setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "📚 Documentation:" -ForegroundColor Cyan
Write-Host "   - Quick Start: GITHUB_SETUP_GUIDE.md" -ForegroundColor Gray
Write-Host "   - Details: .github/GITHUB_INTEGRATION.md" -ForegroundColor Gray
Write-Host ""

if ($DryRun) {
    Write-Host "ℹ️  This was a dry run. No files were modified." -ForegroundColor Yellow
    Write-Host "   Run without -DryRun to apply changes." -ForegroundColor Yellow
}

exit 0
