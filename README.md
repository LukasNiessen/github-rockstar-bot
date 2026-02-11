# Rockstar GitHub - Rockstar Programmer

<div align="center" name="top">
  <img align="center" src="assets/logo.png" width="250" height="250" alt="ArchUnitTS Logo">

<!-- spacer -->
<p></p>

<i>At the recurring and pressing request of a friend.</i>

A simple tool that makes you a highly experienced programmer - 10 years of experience. Or 20 if you wish. Without learning. Highly simple and undetectable.

</div>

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

All cloud options pull the image directly from Docker Hub (`niessenlukas/rockstar`) — no need to push to a private registry.

#### AWS (EventBridge + ECS Fargate)

You need the AWS CLI installed and configured (`aws configure`).

1. Create an ECS cluster:

   ```bash
   aws ecs create-cluster --cluster-name rockstar-cluster
   ```

2. Create an IAM role for the task so ECS can pull the image. Save this as `trust-policy.json`:

   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Principal": { "Service": "ecs-tasks.amazonaws.com" },
         "Action": "sts:AssumeRole"
       }
     ]
   }
   ```

   Then create the role:

   ```bash
   aws iam create-role \
     --role-name rockstar-task-role \
     --assume-role-policy-document file://trust-policy.json

   aws iam attach-role-policy \
     --role-name rockstar-task-role \
     --policy-arn arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy
   ```

3. Register the task definition. Save this as `task-def.json` (replace the placeholder values and your account ID in the role ARN):

   ```json
   {
     "family": "rockstar",
     "networkMode": "awsvpc",
     "requiresCompatibilities": ["FARGATE"],
     "cpu": "256",
     "memory": "512",
     "executionRoleArn": "arn:aws:iam::<account-id>:role/rockstar-task-role",
     "containerDefinitions": [
       {
         "name": "rockstar",
         "image": "niessenlukas/rockstar",
         "essential": true,
         "environment": [
           {
             "name": "REPO_URL",
             "value": "https://github.com/you/your-private-repo"
           },
           { "name": "GITHUB_TOKEN", "value": "github_pat_xxxx" },
           { "name": "GITHUB_USERNAME", "value": "your-username" },
           { "name": "GITHUB_EMAIL", "value": "your@email.com" },
           { "name": "ROCK_DAYS", "value": "1" }
         ]
       }
     ]
   }
   ```

   ```bash
   aws ecs register-task-definition --cli-input-json file://task-def.json
   ```

4. Create a scheduled rule in EventBridge (daily at 2 AM UTC):

   ```bash
   aws events put-rule \
     --name rockstar-daily \
     --schedule-expression "cron(0 2 * * ? *)"
   ```

5. Add the ECS task as the target for the rule. You need a subnet ID (any public subnet in your default VPC works):

   ```bash
   # Find a public subnet
   aws ec2 describe-subnets --query "Subnets[0].SubnetId" --output text
   ```

   Then create the target. You also need an IAM role that allows EventBridge to run ECS tasks. Create it the same way as step 2 but with the principal `events.amazonaws.com` and the policy `AmazonEC2ContainerServiceEventsRole`. Then:

   ```bash
   aws events put-targets \
     --rule rockstar-daily \
     --targets '[{
       "Id": "rockstar-target",
       "Arn": "arn:aws:ecs:<region>:<account-id>:cluster/rockstar-cluster",
       "RoleArn": "arn:aws:iam::<account-id>:role/rockstar-events-role",
       "EcsParameters": {
         "TaskDefinitionArn": "arn:aws:ecs:<region>:<account-id>:task-definition/rockstar",
         "TaskCount": 1,
         "LaunchType": "FARGATE",
         "NetworkConfiguration": {
           "awsvpcConfiguration": {
             "Subnets": ["<subnet-id>"],
             "AssignPublicIp": "ENABLED"
           }
         }
       }
     }]'
   ```

**Console alternative:** If you prefer clicking over CLI, do it all in the AWS Console — **ECS > Create Cluster**, then **ECS > Task Definitions > Create**, then **EventBridge > Rules > Create rule** with schedule `cron(0 2 * * ? *)` targeting your ECS task.

#### Azure (Container Instances + Logic Apps)

You need the Azure CLI installed and logged in (`az login`).

1. Create a resource group (skip if you already have one):

   ```bash
   az group create --name rockstar-rg --location eastus
   ```

2. Create a Logic App via the Azure Portal (this is easier than CLI for Logic Apps):
   - Go to the [Azure Portal](https://portal.azure.com)
   - Search for **Logic Apps** > **Create**
   - Resource group: `rockstar-rg`, name: `rockstar-scheduler`, region: East US > **Review + Create** > **Create**
   - Once deployed, go to the resource > **Logic App Designer**
   - Choose **Recurrence** as the trigger:
     - Interval: `1`
     - Frequency: `Day`
     - At these hours: `2`
     - At these minutes: `0`
     - Time zone: pick yours
   - Click **+ New step** > search for **Azure Container Instances** > select **Create or update a container group**
   - Fill in:
     - Resource group: `rockstar-rg`
     - Container group name: `rockstar-run`
     - Container name: `rockstar`
     - Image: `niessenlukas/rockstar`
     - OS type: `Linux`
   - Under **Environment Variables**, add each one:
     - `REPO_URL` = `https://github.com/you/your-private-repo`
     - `GITHUB_TOKEN` = `github_pat_xxxx`
     - `GITHUB_USERNAME` = `your-username`
     - `GITHUB_EMAIL` = `your@email.com`
     - `ROCK_DAYS` = `1`
   - **Save**

   The Logic App will now spin up a container every day at 2 AM, run Rockstar, and the container stops automatically when done.

**CLI alternative:** If you prefer the command line, you can schedule via `az container create` + a cron trigger using `az logic workflow create`, but the portal is genuinely simpler here.

#### GCP (Cloud Scheduler + Cloud Run Jobs)

You need the `gcloud` CLI installed and a project set up (`gcloud init`).

1. Enable the required APIs:

   ```bash
   gcloud services enable run.googleapis.com cloudscheduler.googleapis.com
   ```

2. Create a Cloud Run Job with the env vars:

   ```bash
   gcloud run jobs create rockstar \
     --image docker.io/niessenlukas/rockstar:latest \
     --set-env-vars REPO_URL=https://github.com/you/your-private-repo \
     --set-env-vars GITHUB_TOKEN=github_pat_xxxx \
     --set-env-vars GITHUB_USERNAME=your-username \
     --set-env-vars GITHUB_EMAIL=your@email.com \
     --set-env-vars ROCK_DAYS=1 \
     --region us-central1 \
     --max-retries 0
   ```

3. Create a service account for the scheduler to invoke the job:

   ```bash
   gcloud iam service-accounts create rockstar-invoker \
     --display-name "Rockstar Scheduler Invoker"

   gcloud run jobs add-iam-policy-binding rockstar \
     --member serviceAccount:rockstar-invoker@<project-id>.iam.gserviceaccount.com \
     --role roles/run.invoker \
     --region us-central1
   ```

4. Create the scheduled trigger (daily at 2 AM UTC):

   ```bash
   gcloud scheduler jobs create http rockstar-daily \
     --location us-central1 \
     --schedule "0 2 * * *" \
     --time-zone "Etc/UTC" \
     --uri "https://us-central1-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/<project-id>/jobs/rockstar:run" \
     --http-method POST \
     --oauth-service-account-email rockstar-invoker@<project-id>.iam.gserviceaccount.com
   ```

5. Test it:

   ```bash
   gcloud run jobs execute rockstar --region us-central1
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
