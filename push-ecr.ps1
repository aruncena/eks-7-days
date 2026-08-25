# Push orders-api to Amazon ECR in ap-south-1.
# Override: $env:AWS_REGION = "ap-south-1"; $env:IMAGE_TAG = "v1"; .\push-ecr.ps1

$ErrorActionPreference = "Stop"
$Region = if ($env:AWS_REGION) { $env:AWS_REGION } else { "ap-south-1" }
$Repo = "orders-api"
$Tag = if ($env:IMAGE_TAG) { $env:IMAGE_TAG } else { "v1" }

$Account = aws sts get-caller-identity --query Account --output text
if (-not $Account) { throw "AWS CLI not authenticated. Run aws configure or set credentials." }

$Uri = "$Account.dkr.ecr.$Region.amazonaws.com"
$Image = "${Uri}/${Repo}:${Tag}"

aws ecr describe-repositories --repository-names $Repo --region $Region 2>$null
if ($LASTEXITCODE -ne 0) {
    aws ecr create-repository --repository-name $Repo --region $Region --image-scanning-configuration scanOnPush=true | Out-Null
    Write-Host "Created ECR repository $Repo"
}

aws ecr get-login-password --region $Region | docker login --username AWS --password-stdin $Uri
docker build -t $Image .
docker push $Image
Write-Host "Pushed $Image"
Write-Host "Set that image in k8s/orders-api.yaml before kubectl apply"
