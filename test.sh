#!/bin/bash

echo "🧪 Testing AWS Read-Only Container"
echo "=================================="

# Test 1: Help command (should work)
echo "Test 1: Help command"
podman run --rm aws-readonly --help
echo ""

# Test 2: List command (should work)
echo "Test 2: List command (s3 ls)"
podman run --rm aws-readonly s3 ls --no-sign-request || echo "Note: This may fail without credentials, but wrapper should allow it"
echo ""

# Test 3: Write command (should be blocked)
echo "Test 3: Write command (s3 rm) - should be BLOCKED"
podman run --rm aws-readonly s3 rm s3://test-bucket/test-file
echo ""

# Test 4: Another write command (should be blocked)
echo "Test 4: Another write command (ec2 terminate-instances) - should be BLOCKED"
podman run --rm aws-readonly ec2 terminate-instances --instance-ids i-1234567890abcdef0
echo ""

echo "✅ Test complete!"