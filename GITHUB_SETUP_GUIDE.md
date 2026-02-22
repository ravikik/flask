# AI Code Review - GitHub Setup Guide

## 🚀 Quick Setup (5 Minutes)

### Step 1: Add Required Secrets

1. Go to your repository on GitHub
2. Navigate to **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**
4. Add:
   - **Name**: `ANTHROPIC_API_KEY`
   - **Value**: Your Claude API key (get from https://console.anthropic.com/)

### Step 2: Copy Workflow Files

The workflow files have been created in `.github/workflows/`:
- `ai-code-review.yml` - PR reviews with comments
- `code-scanning-sarif.yml` - Security scanning integration

### Step 3: Update Repository Reference

Edit both workflow files and replace:
```yaml
git clone https://github.com/YOUR-ORG/AI-CodeReview-Assistant.git
```

With your actual repository URL where you've deployed the AI Code Review Assistant.

**Options:**
- **Option A**: Host the assistant in a separate repo and reference it
- **Option B**: Include it as a submodule in your project
- **Option C**: Use a hosted instance with custom API URL

### Step 4: Commit and Push

```bash
cd C:\Development\AI-CodeReview-Testing\flask
git add .github/
git commit -m "Add AI Code Review workflows"
git push origin main
```

### Step 5: Enable GitHub Actions

1. Go to **Settings** → **Actions** → **General**
2. Under "Actions permissions":
   - Select "Allow all actions and reusable workflows"
3. Click **Save**

### Step 6: Enable Code Scanning (Optional)

For the SARIF workflow to work:

1. Go to **Settings** → **Code security and analysis**
2. Enable **Code scanning**
3. The SARIF workflow will now upload results to the Security tab

---

## 🎯 Deployment Options

### Option A: Reference Hosted Assistant (Recommended)

Host the AI Code Review Assistant separately and reference it:

```yaml
- name: Clone AI Code Review Assistant
  run: |
    git clone https://github.com/your-org/AI-CodeReview-Assistant.git /tmp/reviewer
    cd /tmp/reviewer
    npm ci
```

**Pros**: Single instance, easier updates
**Cons**: Needs network access during CI

### Option B: Include as Submodule

```bash
git submodule add https://github.com/your-org/AI-CodeReview-Assistant.git .ai-reviewer
```

Update workflow:
```yaml
- name: Setup AI Reviewer
  run: |
    git submodule update --init --recursive
    cd .ai-reviewer
    npm ci
```

**Pros**: Versioned with your code
**Cons**: Larger repository, needs submodule management

### Option C: Use Hosted API

If you have a hosted instance of the review server:

```yaml
- name: Run AI Code Review
  run: |
    curl -X POST https://your-review-api.com/api/review/batch \
      -H "Authorization: Bearer ${{ secrets.API_TOKEN }}" \
      -F "files=@changed_files.txt"
```

**Pros**: No setup per repo, centralized
**Cons**: Requires hosting infrastructure

---

## 🔧 Configuration Guide

### Customize Quality Gates

Edit `.github/workflows/ai-code-review.yml`:

```yaml
- name: Check Quality Gate
  run: |
    CRITICAL_COUNT=${{ steps.parse-results.outputs.critical_count }}
    
    # Strict mode - fail on any critical issue
    if [ "$CRITICAL_COUNT" -gt 0 ]; then
      exit 1
    fi
    
    # Moderate mode - allow up to 5 high issues
    if [ "$HIGH_COUNT" -gt 5 ]; then
      exit 1
    fi
    
    # Lenient mode - just warn, never fail
    # exit 0
```

### Adjust File Patterns

Review only specific folders:

```yaml
on:
  pull_request:
    paths:
      - 'src/**/*.py'
      - 'lib/**/*.scala'
      # Ignore test files
      - '!**/test_*.py'
      - '!**/*_test.py'
```

### Change Review Threshold

```yaml
npm run review -- \
  --threshold 80 \        # Require 80/100 minimum score
  --fail-on-high \        # Fail on high severity issues
  --fail-on-critical \    # Fail on critical issues
  $FILE_PATHS
```

### Skip Certain Patterns

```yaml
npm run review -- \
  --skip "*/migrations/*" \
  --skip "*/test/*" \
  --skip "*.generated.py" \
  $FILE_PATHS
```

---

## 📋 Workflow Features

### PR Review Workflow (`ai-code-review.yml`)

**Triggers:**
- Pull request opened
- New commits pushed to PR
- PR reopened

**Features:**
- ✅ Reviews only changed files
- ✅ Posts summary comment on PR
- ✅ Updates existing comment on new commits
- ✅ Uploads detailed JSON/Markdown reports
- ✅ Quality gate checks
- ✅ Artifact retention (30 days)

**Outputs:**
- PR comment with summary
- `review-results.json` artifact
- `review-comment.md` artifact

### SARIF Scanning Workflow (`code-scanning-sarif.yml`)

**Triggers:**
- Push to main/master/develop
- Pull requests to main branches
- Weekly schedule (Sundays at midnight)
- Manual workflow dispatch

**Features:**
- ✅ Scans entire codebase
- ✅ Generates SARIF format
- ✅ Uploads to GitHub Security
- ✅ Limits to 100 files (configurable)
- ✅ Excludes common directories

**Outputs:**
- Security tab findings
- `results.sarif` artifact

---

## 🧪 Testing the Setup

### Test PR Review

1. Create a test branch:
```bash
git checkout -b test/ai-review
```

2. Make a change to a Python/Scala file:
```bash
echo "print('test')" >> test_file.py
git add test_file.py
git commit -m "Test AI review"
git push origin test/ai-review
```

3. Open a PR on GitHub
4. Wait for the review workflow to complete (~2-5 minutes)
5. Check for bot comment on the PR

### Test SARIF Scanning

1. Push to main branch or manually trigger workflow
2. Go to **Actions** → **Code Scanning with AI Review**
3. Wait for completion
4. Check **Security** → **Code scanning** for results

### Troubleshooting Tests

**No workflow running?**
- Check Actions tab for errors
- Verify workflow files are in `.github/workflows/`
- Ensure Actions are enabled in repository settings

**Workflow fails immediately?**
- Check if `ANTHROPIC_API_KEY` secret is set
- Review logs in Actions tab
- Verify API key is valid

**No PR comment?**
- Check workflow completed successfully
- Ensure bot has permissions (Settings → Actions → General → Workflow permissions → Read and write)
- Verify the PR has changed files matching the patterns

---

## 🔒 Security Best Practices

### Protecting Secrets
- ✅ Use GitHub Secrets (never commit API keys)
- ✅ Limit secret access to necessary workflows
- ✅ Rotate API keys periodically
- ✅ Use environment-specific secrets

### Workflow Permissions
Recommended minimum permissions:
```yaml
permissions:
  contents: read          # Read repository code
  pull-requests: write    # Comment on PRs
  security-events: write  # Upload SARIF
  actions: read           # Access artifacts
```

### Branch Protection
Consider adding branch protection rules:
1. **Settings** → **Branches** → **Add rule**
2. Require status checks: "AI-Powered Code Review"
3. This forces review to pass before merging

---

## 📊 Monitoring & Metrics

### View Workflow Runs
- **Actions** tab → Select workflow
- View logs, timing, and success rate
- Download artifacts for detailed reports

### Track Review Metrics
Set up the Observability Dashboard:
1. Configure metrics collection in workflows
2. Send review data to metrics API
3. View trends over time

Add to workflow:
```yaml
- name: Record Metrics
  run: |
    curl -X POST http://your-metrics-api.com/api/metrics \
      -H "Content-Type: application/json" \
      -d '{
        "repository": "${{ github.repository }}",
        "pr_number": "${{ github.event.pull_request.number }}",
        "issues": ${{ steps.parse-results.outputs.total_issues }},
        "score": ${{ steps.parse-results.outputs.avg_score }}
      }'
```

### Cost Tracking
Monitor Claude API usage:
- Track token counts from review results
- Calculate costs (see Anthropic pricing)
- Set up alerts for high usage

---

## 🎯 Advanced Configurations

### Multi-Language Projects

```yaml
- name: Determine Language and Rules
  run: |
    if [[ "$FILE" == *.py ]]; then
      LANG="python"
      RULES="pep8,security,performance"
    elif [[ "$FILE" == *.scala ]]; then
      LANG="scala"
      RULES="spark,functional,security"
    fi
```

### Custom Review Rules

Create `.ai-review-config.json` in repository root:
```json
{
  "threshold": 80,
  "failOnSeverity": ["critical"],
  "skipPatterns": ["*/migrations/*", "*/test/*"],
  "customRules": [
    {
      "name": "No print statements",
      "pattern": "print\\(",
      "severity": "low",
      "message": "Use logging instead of print statements"
    }
  ]
}
```

Load in workflow:
```yaml
- name: Load Custom Config
  run: |
    if [ -f .ai-review-config.json ]; then
      CONFIG="--config .ai-review-config.json"
    fi
    npm run review -- $CONFIG $FILE_PATHS
```

### Parallel Reviews

For large PRs, split review across multiple jobs:
```yaml
jobs:
  split-files:
    # ... split changed files into groups
  
  review-group-1:
    needs: split-files
    # ... review first group
  
  review-group-2:
    needs: split-files
    # ... review second group
  
  combine-results:
    needs: [review-group-1, review-group-2]
    # ... merge results and comment
```

---

## 📱 Notifications

### Slack Integration

Add to workflow:
```yaml
- name: Notify Slack
  if: steps.parse-results.outputs.critical_count > 0
  uses: slackapi/slack-github-action@v1
  with:
    payload: |
      {
        "text": "🚨 Critical issues found in PR #${{ github.event.pull_request.number }}",
        "blocks": [
          {
            "type": "section",
            "text": {
              "type": "mrkdwn",
              "text": "*Critical Issues*: ${{ steps.parse-results.outputs.critical_count }}\n*PR*: <${{ github.event.pull_request.html_url }}|#${{ github.event.pull_request.number }}>"
            }
          }
        ]
      }
  env:
    SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
```

### Email Notifications

Configure in **Settings** → **Notifications** or use workflow:
```yaml
- name: Send Email
  uses: dawidd6/action-send-mail@v3
  with:
    server_address: smtp.gmail.com
    username: ${{ secrets.EMAIL_USERNAME }}
    password: ${{ secrets.EMAIL_PASSWORD }}
    subject: "AI Review: ${{ github.event.pull_request.title }}"
    body: "Review complete. Score: ${{ steps.parse-results.outputs.avg_score }}/100"
    to: team@example.com
```

---

## 🆘 Common Issues & Solutions

### Issue: "API key not found"
**Solution**: Ensure `ANTHROPIC_API_KEY` is added to repository secrets (not environment variables)

### Issue: "Server failed to start"
**Solution**: Check server logs in workflow. Verify dependencies installed correctly.

### Issue: "No files to review"
**Solution**: Check file patterns match your file structure. Review changed files list in logs.

### Issue: "Quality gate always passes"
**Solution**: Quality gate logic may need adjustment. Check threshold values in workflow.

### Issue: "SARIF upload failed"
**Solution**: 
- Enable GitHub Advanced Security (for private repos)
- Check SARIF file is valid JSON
- Verify permissions are set correctly

### Issue: "Review takes too long"
**Solution**:
- Limit files reviewed (use patterns or file count limit)
- Review only changed files in PRs
- Consider caching dependencies

---

## 📚 Next Steps

1. ✅ **Test the workflows** with a sample PR
2. ✅ **Customize quality gates** for your team's standards
3. ✅ **Set up notifications** for critical issues
4. ✅ **Train your team** on interpreting results
5. ✅ **Monitor metrics** to track improvement over time
6. ✅ **Add custom rules** for your specific patterns
7. ✅ **Enable branch protection** to enforce reviews

---

**🎉 GitHub integration complete!** Your repository now has automated AI code reviews on every PR.

For questions or issues, refer to the main documentation or create an issue in the AI Code Review Assistant repository.
