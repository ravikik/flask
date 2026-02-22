# AI Code Review - Quick Reference Card

## 🚀 Quick Commands

### Local Review
```powershell
# Review single file
.\review-code.ps1 -Files "src/app.py"

# Review all Python files
.\review-code.ps1 -Files "src/**/*.py"

# Generate detailed report
.\review-code.ps1 -Mode json -Output report.json
```

### CI/CD Integration
```bash
# Basic review
npm run review -- src/**/*.py

# Strict mode
npm run review -- --fail-on-critical --threshold 80 src/**/*.py

# SARIF output
npm run review -- --format sarif --output results.sarif src/**/*.py
```

## 📋 Workflow Triggers

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `ai-code-review.yml` | PR open/update | Review changed files, comment on PR |
| `code-scanning-sarif.yml` | Push to main, Weekly | Full codebase scan, Security tab |

## 🎯 Quality Gates

| Severity | Default Action | Configurable |
|----------|---------------|--------------|
| Critical | ❌ FAIL | Yes |
| High | ⚠️ WARN | Yes |
| Medium | ℹ️ INFO | Yes |
| Low | ℹ️ INFO | Yes |

**Customize in**: `.github/workflows/ai-code-review.yml` → "Check Quality Gate" step

## 📊 Severity Levels

- 🔴 **Critical**: Security vulnerabilities, data loss risks, severe bugs
- 🟠 **High**: Performance issues, bad practices, moderate security risks
- 🟡 **Medium**: Code quality, maintainability, minor issues
- 🔵 **Low**: Style suggestions, optimizations
- ⚪ **Info**: Educational, FYI

## 🔑 Required Secrets

| Name | Purpose | Get From |
|------|---------|----------|
| `ANTHROPIC_API_KEY` | Claude AI API access | https://console.anthropic.com/ |

**Add at**: Repository → Settings → Secrets and variables → Actions

## 📁 Default File Patterns

**Included:**
- `*.py` - Python files
- `*.scala` - Scala files
- `*.sql` - SQL files
- `*.tf` - Terraform files

**Excluded:**
- `*/tests/*`, `test_*.py`
- `*/node_modules/*`
- `*/.venv/*`, `*/venv/*`
- `*/__pycache__/*`
- `*/build/*`, `*/dist/*`

## 🛠️ Configuration Files

| File | Purpose |
|------|---------|
| `.ai-review-config.json` | Custom rules, thresholds, patterns |
| `.github/workflows/*.yml` | GitHub Actions workflows |
| `review-code.ps1` | Helper script for local reviews |

## 📍 Where to Find Results

### Pull Requests
- Bot comment with summary
- Files changed tab (inline suggestions)
- Actions tab → Artifacts → `review-results.json`

### Security Tab
- Security → Code scanning
- Filter by `ai-code-review` category

### Locally
- `review-results.json` - Full details
- `review-comment.md` - Markdown report
- Console output - Quick summary

## 🔧 Common Customizations

### Change Score Threshold
```yaml
npm run review -- --threshold 80  # Require 80/100
```

### Skip Patterns
```yaml
npm run review -- --skip "*/migrations/*" --skip "*/test/*"
```

### Fail on High Issues
```yaml
npm run review -- --fail-on-high
```

### Output Formats
```yaml
--format summary   # Console-friendly summary
--format json      # Machine-readable JSON
--format markdown  # Formatted markdown
--format sarif     # GitHub Code Scanning format
```

## 📞 Support & Documentation

| Resource | Location |
|----------|----------|
| Quick Setup | `AI-CODE-REVIEW-SETUP.md` |
| GitHub Guide | `GITHUB_SETUP_GUIDE.md` |
| Integration Details | `.github/GITHUB_INTEGRATION.md` |
| Configuration | `.ai-review-config.json` |
| Helper Script | `review-code.ps1` |

## 🧪 Testing Checklist

- [ ] Add `ANTHROPIC_API_KEY` secret
- [ ] Enable GitHub Actions
- [ ] Create test PR with code changes
- [ ] Verify bot comments on PR
- [ ] Check Security tab for SARIF results
- [ ] Review quality gate behavior
- [ ] Test local review script

## 💡 Best Practices

1. **Start with warnings** - Don't fail builds initially
2. **Review locally first** - Faster feedback loop
3. **Tune thresholds** - Adjust based on your codebase
4. **Add custom rules** - Organization-specific patterns
5. **Monitor metrics** - Track improvement over time
6. **Educate team** - Share common issues found

## 🚨 Troubleshooting Quick Fixes

| Problem | Solution |
|---------|----------|
| No PR comments | Check workflow permissions: Settings → Actions → General → Workflow permissions → Read and write |
| API key error | Verify secret name is exactly `ANTHROPIC_API_KEY` |
| Workflow not running | Check file patterns match your files, verify Actions enabled |
| SARIF upload fails | Enable Code Scanning in repository settings |
| Reviews too slow | Limit files, review only changed files in PRs |

## 📈 Metrics to Track

- Average code quality score over time
- Number of issues by severity per PR
- Time to resolve critical issues
- False positive rate
- Developer adoption rate

---

**Version**: 1.0.0 | **Updated**: Feb 2026 | **Support**: See documentation files
