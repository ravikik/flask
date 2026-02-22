# GitHub Integration for AI Code Review Assistant

This repository is configured with automated AI-powered code review using the AI Code Review Assistant.

## 🤖 What Gets Reviewed

The AI assistant automatically reviews:
- **Python** (`.py`) files
- **Scala** (`.scala`) files  
- **SQL** (`.sql`) files
- **Terraform** (`.tf`) files

## 🔄 When Reviews Happen

### Pull Requests
Every PR gets automatically reviewed with:
- ✅ Inline comments on issues found
- 📊 Summary comment with scores and metrics
- 🚦 Quality gate checks (configurable)

### Code Scanning (SARIF)
- Runs on pushes to `main`/`master`/`develop` branches
- Weekly scheduled scans
- Results appear in GitHub Security tab

## 📋 Review Workflow

1. **Open/Update a PR** → Triggers AI review
2. **Review runs** → Analyzes changed files
3. **Results posted** → Bot comments on PR with findings
4. **Quality gate** → Checks critical/high issues
5. **Merge decision** → Based on review results

## ⚙️ Configuration

### Required Secrets

Add these to your repository secrets (Settings → Secrets and variables → Actions):

```
ANTHROPIC_API_KEY=sk-ant-xxxxx  # Your Claude API key
```

### Optional: Self-Hosted Review Server

If you host your own review server:

1. Update workflows to point to your server URL
2. Add server URL to secrets: `CODE_REVIEW_API_URL`

### Quality Gates (Configurable)

Edit `.github/workflows/ai-code-review.yml` to adjust:

```yaml
# Current settings:
- Critical issues: 0 allowed (FAILS build)
- High issues: 5 allowed (WARNING only)
- Minimum score: 70 (WARNING only)
```

To make high issues or low scores fail the build, uncomment the `exit 1` lines in the "Check Quality Gate" step.

## 📊 Review Outputs

### PR Comments
Each PR gets a comment with:
- Overall quality score (0-100)
- Issue count by severity
- Top issues to address
- Specific recommendations

### Artifacts
Every review run uploads:
- `review-results.json` - Full detailed results
- `review-comment.md` - Markdown report
- `results.sarif` - SARIF format for Code Scanning

### Security Tab
SARIF results appear in:
`Repository → Security → Code scanning alerts`

## 🎯 Review Categories

Issues are categorized as:
- **Security** - Vulnerabilities, injection risks
- **Performance** - Inefficiencies, resource issues
- **Best Practice** - Code quality, maintainability
- **Code Structure** - Organization, patterns
- **Data Quality** - Type safety, validation

## 🛠️ Customization

### Adjust Scan Scope

Edit file patterns in workflows:
```yaml
paths:
  - '**.py'
  - 'src/**/*.scala'  # Only scan src folder
```

### Change Review Trigger

```yaml
# Review only on PR ready for review
on:
  pull_request:
    types: [ready_for_review]
```

### Skip Certain Paths

Add to workflow:
```yaml
- name: Run AI Code Review
  run: |
    npm run review -- \
      --skip "*/tests/*" \
      --skip "*/migrations/*" \
      $FILE_PATHS
```

### Custom Rules

Add custom validation rules via the web dashboard:
1. Start local instance: `npm run dev`
2. Go to "Dynamic Rules" page
3. Add organization-specific rules
4. Export and commit to repository

## 🔍 Viewing Results

### In Pull Requests
- Check the "Files changed" tab for inline comments
- Review the bot comment for overall summary
- Download artifacts for detailed JSON/Markdown reports

### In Security Tab
1. Go to `Security` → `Code scanning`
2. Filter by `ai-code-review` category
3. View all findings with context and recommendations

### In Actions Tab
1. Go to `Actions` → Select workflow run
2. Download artifacts for full reports
3. View logs for detailed execution trace

## 💡 Best Practices

### For Developers
1. **Run locally first** using the CLI for faster feedback
2. **Address critical issues** before requesting review
3. **Review AI suggestions** - they're recommendations, not requirements
4. **Add context** in PR descriptions for ambiguous code

### For Teams
1. **Start with warnings** - Don't fail builds initially
2. **Tune thresholds** based on your codebase
3. **Review false positives** and adjust rules
4. **Track metrics** via Observability Dashboard
5. **Educate team** on common issues found

## 🚨 Troubleshooting

### Review not running?
- Check workflow file syntax
- Verify `ANTHROPIC_API_KEY` secret is set
- Look for errors in Actions tab

### No comments on PR?
- PR may have no changed files matching patterns
- Check bot permissions (needs `pull-requests: write`)
- Review workflow logs for errors

### Quality gate failing unexpectedly?
- Adjust thresholds in workflow
- Review specific issues found
- Consider if critical issues are valid

### SARIF upload failed?
- Check SARIF file is valid JSON
- Ensure `security-events: write` permission
- Verify GitHub Advanced Security is enabled

## 📚 Additional Resources

- **Main Documentation**: See `AI-CODE-REVIEW-SETUP.md`
- **CLI Tool**: Run `npm run review:help`
- **Web Dashboard**: Start with `npm run dev`
- **VSCode Extension**: See `vscode-extension/README.md`

## 🔐 Security Considerations

- API keys stored as GitHub Secrets (encrypted)
- Reviews run in isolated GitHub Actions runners
- No code is sent to third parties (except Claude API for AI analysis)
- SARIF results visible to repository collaborators only
- Artifacts auto-expire after retention period

## 📈 Metrics & Observability

Track review metrics:
1. Start observability dashboard locally
2. View historical review data
3. Monitor token usage and costs
4. Generate chargeback reports per team/repo

---

**Questions?** Check the full documentation or open an issue.
