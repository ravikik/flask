# 🤖 AI Code Review - GitHub Integration

This directory contains automated AI-powered code review workflows for GitHub Actions.

## ✨ What's Included

### Workflow Files
- **`ai-code-review.yml`** - Automated PR reviews with inline comments
- **`code-scanning-sarif.yml`** - Security scanning integration

### Documentation
- **`GITHUB_INTEGRATION.md`** - Detailed integration guide
- **`GITHUB_SETUP_GUIDE.md`** - Step-by-step setup instructions
- **`QUICK_REFERENCE.md`** - Quick command reference card

### Configuration
- **`.ai-review-config.json`** - Custom rules and settings
- **`setup-github.ps1`** - Automated setup script

## 🚀 Quick Start (3 Steps)

### 1. Add API Key Secret
```
Repository → Settings → Secrets and variables → Actions
→ New repository secret
→ Name: ANTHROPIC_API_KEY
→ Value: <your-key-from-anthropic>
```

### 2. Run Setup Script
```powershell
cd C:\Development\AI-CodeReview-Testing\flask
.\setup-github.ps1 -RepoUrl "https://github.com/your-org/AI-CodeReview-Assistant"
```

### 3. Commit & Push
```bash
git add .github/ *.md *.ps1 *.json
git commit -m "Add AI Code Review integration"
git push origin main
```

## ✅ Verify Setup

Create a test PR:
```bash
git checkout -b test/ai-review
echo "print('test')" >> test_file.py
git add test_file.py
git commit -m "Test AI review"
git push origin test/ai-review
```

Then open a PR on GitHub and watch for the AI review bot comment!

## 📚 Documentation Overview

| File | Purpose | When to Read |
|------|---------|--------------|
| `QUICK_REFERENCE.md` | Command cheat sheet | Daily use |
| `GITHUB_SETUP_GUIDE.md` | Complete setup guide | Initial setup, troubleshooting |
| `GITHUB_INTEGRATION.md` | Integration details | Understanding workflows |
| `.ai-review-config.json` | Configuration | Customizing rules |

## 🎯 What Gets Reviewed

- **Languages**: Python, Scala, SQL, Terraform
- **When**: Pull requests, pushes to main, weekly scans
- **What**: Security, performance, best practices, code quality
- **Output**: PR comments, Security tab, downloadable reports

## 🔧 Customization

### Adjust Quality Gates
Edit `.github/workflows/ai-code-review.yml`:
```yaml
# Line ~140 - Check Quality Gate step
if [ "$CRITICAL_COUNT" -gt 0 ]; then
  exit 1  # Fail on critical issues
fi
```

### Add Custom Rules
Edit `.ai-review-config.json`:
```json
{
  "customRules": [
    {
      "id": "your-rule",
      "pattern": "regex-pattern",
      "severity": "high",
      "message": "Your message"
    }
  ]
}
```

### Change File Patterns
Edit workflow files:
```yaml
paths:
  - '**.py'
  - 'src/**/*.scala'  # Only src folder
```

## 📊 Features

✅ Automated PR reviews  
✅ Inline code comments  
✅ Quality score tracking  
✅ Security vulnerability detection  
✅ Performance issue identification  
✅ Best practice enforcement  
✅ SARIF output for GitHub Security  
✅ Configurable quality gates  
✅ Custom rule support  
✅ Multi-language support  

## 🆘 Troubleshooting

**Workflows not running?**
- Check Actions are enabled: Settings → Actions → General
- Verify workflow files are in `.github/workflows/`

**No PR comments?**
- Check bot has write permissions: Settings → Actions → Workflow permissions → Read and write
- Review Action logs for errors

**SARIF upload fails?**
- Enable Code Scanning: Settings → Code security → Enable code scanning
- Verify SARIF file is valid JSON

## 📈 Next Steps

1. ✅ Test with a sample PR
2. ✅ Review and adjust quality gates
3. ✅ Add custom rules for your project
4. ✅ Set up notifications (Slack, email)
5. ✅ Enable branch protection with review requirements
6. ✅ Train team on interpreting results

## 🔗 Resources

- **Anthropic API**: https://console.anthropic.com/
- **GitHub Actions Docs**: https://docs.github.com/en/actions
- **SARIF Spec**: https://sarifweb.azurewebsites.net/

---

**Questions?** See `GITHUB_SETUP_GUIDE.md` for detailed instructions and troubleshooting.
