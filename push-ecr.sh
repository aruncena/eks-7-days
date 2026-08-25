#!/usr/bin/env bash
# Push orders-api to Amazon ECR.
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
REPO="orders-api"
TAG="${IMAGE_TAG:-v1}"
ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
URI="${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com"
IMAGE="${URI}/${REPO}:${TAG}"

aws ecr describe-repositories --repository-names "$REPO" --region "$REGION" >/dev/null 2>&1 \
  || aws ecr create-repository --repository-name "$REPO" --region "$REGION" \
       --image-scanning-configuration scanOnPush=true >/dev/null

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$URI"
docker build -t "$IMAGE" .
docker push "$IMAGE"
echo "Pushed $IMAGE"
echo "Set that image in k8s/orders-api.yaml before kubectl apply"
