#!/bin/bash

# Build the base image first
echo "Building base image..."
podman build -f Containerfile.base -t aws-readonly-base:latest .

# Build the application image
echo "Building application image..."
podman build -f Containerfile -t aws-readonly:latest .

echo "✅ Build complete!"
echo ""
echo "Usage examples:"
echo "  podman run --rm -v ~/.aws:/home/awsuser/.aws:ro aws-readonly s3 ls"
echo "  podman run --rm -v ~/.aws:/home/awsuser/.aws:ro aws-readonly ec2 describe-instances"
echo "  podman run --rm -v ~/.aws:/home/awsuser/.aws:ro aws-readonly s3 rm s3://bucket/file  # This will be blocked"