# GitHub Renovate Setup Guide

This guide explains how to configure Renovate for automated dependency updates in your GitHub repository.

Renovate monitors your project dependencies, detects available updates, and automatically creates Pull Requests so you can review and maintain your dependencies.

## 1. Create a GitHub Personal Access Token

Renovate requires a GitHub Personal Access Token (PAT) to access your repository and perform dependency updates.

We recommend using a **Fine-grained personal access token** with access limited to the repository where Renovate will run.

### Generate a token

1. Open [GitHub Personal Access Tokens](https://github.com/settings/personal-access-tokens).
2. Select **Fine-grained tokens**.
3. Click **Generate new token**.
4. Configure the following:

| Setting               | Value                                         |
| --------------------- | --------------------------------------------- |
| Token name            | `RENOVATE_TOKEN`                              |
| Expiration            | Choose an appropriate expiration period       |
| Resource owner        | Your GitHub account or organization           |
| Repository access     | Only select repositories                      |
| Selected repositories | Select the repository where Renovate will run |

### Configure repository permissions

Under **Repository permissions**, configure:

| Permission    | Access         | Purpose                                              |
| ------------- | -------------- | ---------------------------------------------------- |
| Contents      | Read and write | Read repository files and update dependency branches |
| Pull requests | Read and write | Create and update Pull Requests                      |
| Issues        | Read and write | Create and update the Dependency Dashboard           |
| Metadata      | Read-only      | Access repository metadata                           |

Leave other permissions at their default unless your project requires additional access.

5. Click **Generate token**.
6. Copy the generated token immediately and store it securely.

**Important:** GitHub only displays the complete token when it is generated. Do not share it or commit it to your repository.

## 2. Configure the RENOVATE_TOKEN Secret

After generating your token, add it to your GitHub repository as an Actions secret.

1. Open your GitHub repository.
2. Navigate to **Settings**.
3. Select **Secrets and variables → Actions**.
4. Under the Repository secrets section, click **New repository secret**.
5. Configure the following:

| Field  | Value                                      |
| ------ | ------------------------------------------ |
| Name   | `RENOVATE_TOKEN`                           |
| Secret | Paste your generated personal access token |

6. Click **Add secret**.

Renovate will use this secret when executing the GitHub Actions workflow.

## 3. Verify the GitHub Actions Workflow

ForgeKit generates the Renovate GitHub Actions workflow for your repository.

Navigate to:

**GitHub Repository → Actions**

Find the Renovate workflow and verify that it is enabled.

Make sure the workflow references the repository secret:

```yaml
env:
  RENOVATE_TOKEN: ${{ secrets.RENOVATE_TOKEN }}
```

The workflow should use this token when executing Renovate.

## 4. Run Renovate

Once the token and workflow are configured:

1. Open your repository's **Actions** tab.
2. Select the Renovate workflow.
3. Click **Run workflow** to trigger it manually.
4. Wait for the workflow to complete.
5. Check the repository's Issues and Pull Requests tabs.

On its initial run, Renovate should detect your project's dependencies and create a **Dependency Dashboard** issue.

The dashboard provides an overview of available dependency updates and allows you to control which updates Renovate processes.

## 5. Review the Dependency Dashboard

Open the Dependency Dashboard issue created by Renovate.

You can use it to:

- View detected dependencies and available updates.
- Track updates waiting for their scheduled maintenance window.
- Request specific dependency updates.
- Trigger all updates awaiting schedule.
- Rebase all open Renovate Pull Requests.
- Review configuration migration requests.

Renovate creates Pull Requests according to your configuration, scheduling rules, and PR limits.

## 6. Review and Merge Dependency Updates

When Renovate creates Pull Requests, review each update before merging.

Recommended review process:

1. Review the dependency version changes.
2. Check the package changelog or release notes.
3. Look for breaking changes, especially major updates.
4. Wait for automated CI checks to complete.
5. Test the application when necessary.
6. Merge the Pull Request once everything is verified.

**Recommended practice:**

- Patch updates: Review changes and CI results.
- Minor updates: Review release notes and CI results.
- Major updates: Carefully review migration guides and thoroughly test your application.

## 7. Maintain Your RENOVATE_TOKEN

Personal access tokens can expire or be revoked.

If Renovate starts failing with authentication or permission errors:

1. Check whether your token has expired.
2. Verify that its repository access and permissions are still correct.
3. Generate a replacement token if necessary.
4. Update the `RENOVATE_TOKEN` repository secret with the new value.
5. Rerun the Renovate workflow.

You do not need to modify your Renovate configuration when simply replacing an expired token.

---

## Setup Checklist

Before considering Renovate fully configured, verify the following:

- [ ] Fine-grained personal access token created.
- [ ] Correct repository selected.
- [ ] Required repository permissions configured.
- [ ] `RENOVATE_TOKEN` added to repository Actions secrets.
- [ ] Renovate GitHub Actions workflow enabled.
- [ ] Renovate workflow executed successfully.
- [ ] Dependency Dashboard created.
- [ ] Dependency updates detected successfully.

**Setup complete!**

Renovate is now configured to monitor your dependencies and propose updates through Pull Requests.
