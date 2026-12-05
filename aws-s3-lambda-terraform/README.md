# AWS S3 → Lambda → S3 with Terraform and GitHub Actions OIDC

This project copies objects from a source S3 bucket to a target S3 bucket when files are uploaded. Terraform manages the AWS resources. GitHub Actions deploys after changes reach `main`, using GitHub OIDC to obtain temporary AWS credentials (no long-lived AWS keys in GitHub).

## Architecture

1. An object is uploaded to the source S3 bucket.
2. S3 sends an `ObjectCreated` notification to Lambda.
3. Lambda reads the source object and copies it to the target bucket, preserving its key.
4. Terraform manages the buckets, Lambda, IAM roles/policies, notification, GitHub OIDC provider, and deployment role.
5. GitHub Actions assumes the deployment role through OIDC on pushes to `main`.

## Repository layout

```text
.
├── .github/workflows/
│   ├── deploy.yml
│   └── validate.yml
├── lambda/app.py
├── modules/
│   ├── github-oidc/
│   └── s3-lambda-copy/
├── main.tf
├── providers.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars.example
└── README.md
```

## Prerequisites

- AWS account and a local AWS identity permitted to bootstrap this stack.
- AWS CLI v2, Terraform 1.6+, Git, and a GitHub repository.
- Two globally unique S3 bucket names.
- Recommended local authentication: AWS IAM Identity Center (SSO).

## 1. Create the Terraform state bucket

The backend bucket must exist before `terraform init`. Use a dedicated bucket, not either application bucket. Example for `eu-west-2` (replace the name):

```bash
aws s3api create-bucket --bucket YOUR-UNIQUE-TERRAFORM-STATE-BUCKET --region eu-west-2 --create-bucket-configuration LocationConstraint=eu-west-2

aws s3api put-bucket-versioning --bucket YOUR-UNIQUE-TERRAFORM-STATE-BUCKET --versioning-configuration Status=Enabled

aws s3api put-public-access-block --bucket YOUR-UNIQUE-TERRAFORM-STATE-BUCKET --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws s3api put-bucket-encryption --bucket YOUR-UNIQUE-TERRAFORM-STATE-BUCKET --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
```

Edit `providers.tf` and replace `YOUR-UNIQUE-TERRAFORM-STATE-BUCKET`. The example uses S3 native lockfiles (`use_lockfile = true`), so no DynamoDB lock table is needed. Restrict access to the state bucket; Terraform state may contain sensitive data.

## 2. Configure local AWS CLI credentials

Recommended: use IAM Identity Center (SSO), not permanent IAM user keys.

```bash
aws configure sso
aws sso login --profile dev
aws sts get-caller-identity --profile dev
```

Select the appropriate account and permission set. Set the profile for the terminal session:

macOS/Linux:
```bash
export AWS_PROFILE=dev
export AWS_REGION=eu-west-2
```

Windows PowerShell:
```powershell
$env:AWS_PROFILE = "dev"
$env:AWS_REGION = "eu-west-2"
```

In VS Code, install the HashiCorp Terraform, AWS Toolkit, and Python extensions if desired. Use the same `dev` AWS CLI profile in AWS Toolkit. Terraform's AWS provider automatically reads the selected CLI profile.

## 3. Configure Terraform inputs

Copy the example file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Windows PowerShell:
```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`. Set your GitHub owner/organization and repository name, and choose globally unique source and target bucket names. The buckets must be different. The sample filters only objects under `incoming/` whose keys end in `.csv`. Set either filter to `""` to disable it.

`terraform.tfvars` is ignored by Git. Do not commit secrets.

## 4. Bootstrap AWS locally (one time)

The first deployment must be performed locally because it creates the GitHub OIDC provider and IAM role that GitHub Actions will subsequently use.

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Get the deployment role ARN:

```bash
terraform output -raw github_actions_role_arn
```

**Security warning:** The sample GitHub deployment role attaches AWS managed `AdministratorAccess` to make the demonstration easy to bootstrap. This is broad access and is not suitable for production. Replace it with a reviewed least-privilege policy scoped to the resources and API actions required by this stack, including narrowly scoped `iam:PassRole`. Protect the state bucket and restrict who can merge workflow and Terraform changes.

## 5. Configure GitHub

In the repository, go to **Settings → Secrets and variables → Actions → Variables → New repository variable**.

Create:

| Name | Value |
|---|---|
| `AWS_ROLE_ARN` | Output from `terraform output -raw github_actions_role_arn` |

No `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, or session-token secrets are required. The workflow requests an OIDC token using `id-token: write` and exchanges it for temporary AWS credentials.

The trust policy only permits this subject:

```text
repo:OWNER/REPOSITORY:ref:refs/heads/main
```

The owner, repository, and branch must match the Terraform inputs. If you change the branch, update the trust policy through Terraform.

## 6. Push to GitHub

Create an empty repository, then run these commands from the project directory:

```bash
git init
git add .
git commit -m "Initial S3 Lambda Terraform implementation"
git branch -M main
git remote add origin https://github.com/YOUR_OWNER/YOUR_REPOSITORY.git
git push -u origin main
```

`validate.yml` runs formatting and validation on pull requests without AWS credentials. `deploy.yml` runs on pushes to `main` (including merges) and manual dispatch. It authenticates using OIDC, runs Terraform init/format/validate/plan, and applies the saved plan.

After your first `terraform init`, commit `.terraform.lock.hcl` so provider selections are reproducible. The lock file is generated for your platform and is not included in this starter ZIP.

## 7. Test the file transfer

With the sample filters, upload a `.csv` under the `incoming/` prefix:

```bash
printf 'id,name\n1,Ada\n' > sample.csv
aws s3 cp sample.csv s3://YOUR-SOURCE-BUCKET/incoming/sample.csv
aws s3 ls s3://YOUR-TARGET-BUCKET/incoming/
```

You should see `sample.csv` in the target bucket. Tail Lambda logs:

```bash
aws logs tail /aws/lambda/s3-file-transfer-copy-function --follow
```

## Deployment lifecycle

1. Create a feature branch and change Lambda or Terraform code.
2. Push the branch and open a pull request to `main`.
3. The validation workflow runs.
4. Review and merge the pull request.
5. The push to `main` starts the deployment workflow.
6. Terraform updates infrastructure and deploys the Lambda ZIP when its source hash changes.

The Lambda ZIP is generated from `lambda/app.py`. If you add third-party Python dependencies, package them into the ZIP, a Lambda layer, or a container image.

## Operational and security notes

- S3 notifications are at-least-once and may be duplicated. The sample copy overwrites the same destination key, which is generally safe for this simple operation; more complex processing needs idempotency/deduplication.
- The notification is configured only on the source bucket. Do not add the same trigger to the target bucket, or you risk recursive invocations.
- S3 `CopyObject` supports single-copy operations up to 5 GB. Use multipart copy for larger objects.
- The example uses SSE-S3 (AES256). If you use SSE-KMS, grant the Lambda role and KMS key policy the required permissions.
- Both buckets have versioning, encryption, and public-access blocking enabled.
- The Lambda execution role has source `s3:GetObject`, target `s3:PutObject`, and CloudWatch logging permissions.
- Keep Terraform state encrypted, versioned, and access-controlled.
- The workflow concurrency group prevents overlapping applies from this workflow.
- For production, pin GitHub Actions to reviewed full commit SHAs and update them through a controlled process.
- Use separate state keys, buckets, Lambda functions, and OIDC deployment roles for dev/UAT/prod. Add GitHub Environment approvals for production.
- If you use GitHub Environments, the OIDC `sub` claim changes to an environment subject; update the IAM trust policy accordingly.
- `terraform destroy` removes managed infrastructure. Review data retention and empty buckets as required before destroying.

## Troubleshooting

**`Not authorized to perform sts:AssumeRoleWithWebIdentity`:** Check the `AWS_ROLE_ARN` repository variable, OIDC provider URL and audience, trust policy owner/repository/branch, and `id-token: write` permission.

**Terraform cannot access the backend:** Check that the state bucket exists in the configured region and that the local identity or GitHub role has S3 permissions to the state bucket and lockfile.

**S3 does not invoke Lambda:** Check that the object key matches the prefix/suffix filters, and verify the S3 notification and Lambda invoke permission.

**Lambda gets `AccessDenied`:** Verify the Lambda execution role allows `s3:GetObject` on source object ARNs and `s3:PutObject` on target object ARNs. Check KMS permissions too if using SSE-KMS.
