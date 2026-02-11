# Rockstar

At the recurring and pressing request of a friend.

A simple tool that makes you a highly experienced programmer - 10 years of experience. Or 20 if you wish. Without learning.

Highly simple and undetectable.

## Prerequisites

1. **Docker** installed on your machine
2. A **private** GitHub repository (see [Stay Undetected](#stay-undetected))
3. A **GitHub fine-grained token** with push access to that repo (see [How to Get the GitHub Token](#how-to-get-the-github-token))
4. **Private contributions visible** on your GitHub profile (see [Show Private Contributions](#show-private-contributions))

## Quickstart

The image is on Docker Hub. Just pull and run:

```bash
docker run --rm \
  -e REPO_URL=https://github.com/you/your-private-repo \
  -e GITHUB_TOKEN=github_pat_xxxx \
  -e GITHUB_USERNAME="your-username" \
  -e GITHUB_EMAIL="your-email@example.com" \
  -e ROCK_DAYS=7 \
  niessenlukas/rockstar
```

That's it. Done.

**Important:** `GITHUB_EMAIL` must match the email on your GitHub account, otherwise GitHub won't link the commits to your profile and they won't show on your contribution graph.

### Environment Variables

| Variable          | Required | Default | Description                                 |
| ----------------- | -------- | ------- | ------------------------------------------- |
| `REPO_URL`        | Yes      | —       | HTTPS URL of your **private** repository    |
| `GITHUB_TOKEN`    | Yes      | —       | GitHub fine-grained personal access token   |
| `GITHUB_USERNAME` | Yes      | —       | Your GitHub username                        |
| `GITHUB_EMAIL`    | Yes      | —       | Your GitHub email (must match your account) |
| `ROCK_DAYS`       | No       | `3`     | Number of days to rock                      |

## Stay Undetected

You **MUST** push to a **private** repository.

If you push to a public repository, everyone can see it, and anyone with basic IT knowledge will know exactly what you did — party over. With a private repo, you are absolutely bulletproof.

The downside is that you need to provide credentials (the `GITHUB_TOKEN`) so the container can clone and push. But as long as the repo stays private, you're golden.

### Show Private Contributions

By default, GitHub does **not** show contributions to private repos on your profile. You need to turn this on, otherwise nobody will see your rocking.

1. Go to your GitHub profile page (`github.com/<your-username>`)
2. Find the contribution graph (the green squares calendar)
3. Click the **Contribution settings** dropdown (right above the graph)
4. Check **Private contributions**

That's it — your private repo commits now show up as green squares on your profile, but nobody can see which repo they came from.

## Staying Consistent (Cron Jobs)

Running it once is nice, but if you want your contribution graph to look like you code every day, you need to run Rockstar on a schedule. That means a cron job.

You have two options:

- **Local machine** — simple, but only works when your machine is on
- **Cloud** — always running, a few cents/month at most

The examples below run Rockstar once daily at 2 AM. Adjust the schedule to your liking.

No need to pull the image manually — `docker run` automatically pulls it if it's not cached locally.

---

### Local Cron Jobs

Note: Your Docker Desktop must be running for this to work, and it only works when your machine is on. If the machine is off, you can however just consider these days a rockstar vacation - your GitHub will mark them as grey. But hey: even Rockstars are on vacation sometimes!

#### Linux

Edit your crontab:

```bash
crontab -e
```

Add this line:

```
0 2 * * * docker run --rm -e REPO_URL=https://github.com/you/repo -e GITHUB_TOKEN=your_token -e GITHUB_USERNAME="your-username" -e GITHUB_EMAIL="your@email.com" -e ROCK_DAYS=1 niessenlukas/rockstar
```

#### macOS

Same as Linux — macOS ships with cron:

```bash
crontab -e
```

```
0 2 * * * docker run --rm -e REPO_URL=https://github.com/you/repo -e GITHUB_TOKEN=your_token -e GITHUB_USERNAME="your-username" -e GITHUB_EMAIL="your@email.com" -e ROCK_DAYS=1 niessenlukas/rockstar
```

Make sure Docker Desktop is running. If you prefer `launchd`, create a plist in `~/Library/LaunchAgents/`, but cron is simpler.

#### Windows

Use Task Scheduler:

1. Open **Task Scheduler** (search for it in Start)
2. Click **Create Basic Task**
3. Name it `Rockstar`, click Next
4. Trigger: **Daily**, set time to 2:00 AM, click Next
5. Action: **Start a program**
6. Program/script: `docker`
7. Arguments: `run --rm -e REPO_URL=https://github.com/you/repo -e GITHUB_TOKEN=your_token -e GITHUB_USERNAME="your-username" -e GITHUB_EMAIL=your@email.com -e ROCK_DAYS=1 niessenlukas/rockstar`
8. Finish

Make sure Docker Desktop is running and set to start on login.

---

### Cloud Cron Jobs

For all cloud options below, you can pull the image directly from Docker Hub (`niessenlukas/rockstar`), or push it to the platform's own registry if you prefer.

#### AWS (CloudWatch Events + ECS Fargate)

1. Create an ECS cluster and task definition. Fastest way via CLI:

   ```bash
   aws ecs create-cluster --cluster-name rockstar-cluster

   # Register a Fargate task definition
   # (create task-def.json with image niessenlukas/rockstar, all env vars, 0.25 vCPU, 0.5 GB)
   aws ecs register-task-definition --cli-input-json file://task-def.json

   # Create a scheduled rule (daily at 2 AM UTC)
   aws events put-rule --name rockstar-daily --schedule-expression "cron(0 2 * * ? *)"

   # Add the ECS task as a target for the rule
   aws events put-targets --rule rockstar-daily --targets <ecs-target-json>
   ```

   Or just do it in the AWS Console: **ECS > Clusters > Create**, then **EventBridge > Rules > Create rule** with a scheduled cron targeting the ECS task.

#### Azure (Container Instances + Logic Apps)

1. Create a Logic App with a **Recurrence** trigger (daily at 2 AM) that starts an Azure Container Instance:
   - Go to **Logic Apps > Create**
   - Add a **Recurrence** trigger, set to 1 day
   - Add action **Create container group** (Azure Container Instances)
   - Image: `niessenlukas/rockstar`
   - Set env vars (`REPO_URL`, `GITHUB_TOKEN`, `GITHUB_USERNAME`, `GITHUB_EMAIL`, `ROCK_DAYS`) and resource group
   - Save

   Alternatively, use a simple **Azure CLI cron** via an Azure VM if you already have one running.

#### GCP (Cloud Scheduler + Cloud Run Jobs)

1. Create a Cloud Run Job and schedule it:

   ```bash
   gcloud run jobs create rockstar \
     --image docker.io/niessenlukas/rockstar:latest \
     --set-env-vars REPO_URL=https://github.com/you/repo,GITHUB_TOKEN=your_token,GITHUB_USERNAME=your-username,GITHUB_EMAIL=your@email.com,ROCK_DAYS=1 \
     --region us-central1

   gcloud scheduler jobs create http rockstar-daily \
     --schedule "0 2 * * *" \
     --uri "https://<region>-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/<project-id>/jobs/rockstar:run" \
     --http-method POST \
     --oauth-service-account-email <your-sa>@<project-id>.iam.gserviceaccount.com
   ```

---

## Build the Image Yourself (Optional)

If you don't want to use the Docker Hub image, the Dockerfile is in the root of this repo:

```bash
git clone https://github.com/LukasNiessen/rockstar-bot.git
cd rockstar-bot
docker build -t rockstar .
docker run --rm \
  -e REPO_URL=https://github.com/you/your-private-repo \
  -e GITHUB_TOKEN=github_pat_xxxx \
  -e GITHUB_USERNAME="your-username" \
  -e GITHUB_EMAIL="your-email@example.com" \
  -e ROCK_DAYS=7 \
  rockstar
```

---

## How to Get the GitHub Token

1. GitHub > Profile picture > **Settings**
2. Left sidebar > **Developer settings** > **Personal access tokens** > **Fine-grained tokens**
3. **Generate new token**

- **Token name**: e.g. `rockstar-bot-read-write-single-repo`
- **Expiration**: Select **No expiration**
- **Resource owner**: Your username (or org name if the repo is in an organization)
- **Repository access**: **Only select repositories** > search/select the one you want to use

- **Permissions** (Repository permissions section):
  - **Contents** > **Read and write** (allows clone/pull + push/commit)
  - (Optional) **Metadata** > Read-only (usually auto-included)
  - Leave all other permissions at **No access**

4. **Generate token** > copy immediately (starts with `github_pat_...`) — store securely!

**Notes**:

- This token works **only** for the selected repo.
- For push: Uses HTTPS + token (e.g. `https://x-access-token:TOKEN@github.com/...`).
- Regenerate/rotate periodically for security.
