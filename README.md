# AWS CLI Read-Only Container

A secure containerized AWS CLI that only allows read-only operations, preventing accidental write/delete commands.

## Problem

When working with elevated AWS permissions, it's easy to accidentally run destructive commands. This project provides a secure wrapper that blocks all write operations while allowing read-only access to AWS resources.

## Solution

Uses Podman/Docker containers with a wrapper script that:
- ✅ Allows: `list`, `describe`, `get`, `head`, `show`, `help`, `version` operations
- ❌ Blocks: All write operations (`create`, `delete`, `put`, `update`, etc.)
- 🔒 Prevents bypass by replacing the AWS CLI binary inside the container

## Quick Start

```bash
# Build the containers
make build

# Test the read-only enforcement
make test

# Run AWS CLI commands
make run ARGS='s3 ls'
make run ARGS='ec2 describe-instances'

# Try a write operation (will be blocked)
make run ARGS='s3 rm s3://bucket/file'
```

## Usage

### With Make (Recommended)
```bash
make run ARGS='s3 ls'
make run ARGS='ec2 describe-instances --region us-east-1'
make run ARGS='iam list-users'
```

### Direct Podman/Docker
```bash
# Build images
podman build -f Containerfile.base -t aws-readonly-base:latest .
podman build -f Containerfile -t aws-readonly:latest .

# Run with AWS credentials mounted
podman run --rm -v ~/.aws:/home/awsuser/.aws:ro aws-readonly s3 ls
podman run --rm -v ~/.aws:/home/awsuser/.aws:ro aws-readonly ec2 describe-instances
```

## Files

- `Containerfile.base` - Base image with AWS CLI v2
- `Containerfile` - Application image with read-only wrapper
- `aws-readonly` - Bash wrapper script that enforces read-only operations
- `Makefile` - Build and run commands
- `build.sh` - Build script for both images
- `test.sh` - Test suite for validation

## Security Features

1. **Container Isolation** - AWS CLI runs in isolated container
2. **Binary Replacement** - Original `aws` binary moved to prevent bypass
3. **Pattern Matching** - Only allows commands containing read-only keywords
4. **Non-root User** - Runs as `awsuser` inside container
5. **Read-only Credential Mount** - AWS credentials mounted as read-only

## Allowed Operations

The wrapper allows commands containing these keywords:
- `list` (e.g., `s3 ls`, `ec2 list-instances`)
- `describe` (e.g., `ec2 describe-instances`)
- `get` (e.g., `s3 get-object`)
- `head` (e.g., `s3 head-object`)
- `show` (e.g., `s3api show-bucket-location`)
- `help` and `version`

## Blocked Operations

All other operations are blocked, including:
- `create`, `put`, `upload`
- `delete`, `remove`, `terminate`
- `update`, `modify`, `change`
- `start`, `stop`, `reboot`

## Requirements

- Podman or Docker
- AWS credentials configured in `~/.aws/`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test with `make test`
5. Submit a pull request

## License

MIT License - see LICENSE file for details.