.PHONY: build test run clean help

# Default target
all: build

# Build both base and application images
build:
	@echo "Building base image..."
	podman build -f Containerfile.base -t aws-readonly-base:latest .
	@echo "Building application image..."
	podman build -f Containerfile -t aws-readonly:latest .
	@echo "✅ Build complete!"

# Run test suite
test: build
	@echo "🧪 Testing AWS Read-Only Container"
	@echo "=================================="
	@echo "Test 1: Help command"
	@podman run --rm aws-readonly --help
	@echo ""
	@echo "Test 2: List command (s3 ls)"
	@podman run --rm aws-readonly s3 ls --no-sign-request || echo "Note: This may fail without credentials, but wrapper should allow it"
	@echo ""
	@echo "Test 3: Write command (s3 rm) - should be BLOCKED"
	@podman run --rm aws-readonly s3 rm s3://test-bucket/test-file
	@echo ""
	@echo "Test 4: Another write command (ec2 terminate-instances) - should be BLOCKED"
	@podman run --rm aws-readonly ec2 terminate-instances --instance-ids i-1234567890abcdef0
	@echo ""
	@echo "✅ Test complete!"

# Run interactive AWS CLI with mounted AWS credentials
run: build
	podman run --rm -it \
		-v ~/.aws:/home/awsuser/.aws:ro \
		-v $(PWD):/app \
		aws-readonly $(ARGS)

# Clean up images
clean:
	-podman rmi aws-readonly:latest aws-readonly-base:latest
	@echo "✅ Images cleaned"

# Show help
help:
	@echo "Available targets:"
	@echo "  build  - Build the Docker images"
	@echo "  test   - Run test suite"
	@echo "  run    - Run AWS CLI with credentials mounted (use ARGS='...' for commands)"
	@echo "  clean  - Remove built images"
	@echo "  help   - Show this help"
	@echo ""
	@echo "Examples:"
	@echo "  make run ARGS='s3 ls'"
	@echo "  make run ARGS='ec2 describe-instances'"