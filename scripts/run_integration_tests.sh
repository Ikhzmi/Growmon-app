#!/bin/bash

# Script untuk menjalankan integration tests
# Usage: ./scripts/run_integration_tests.sh [test_file] [device_id]

set -e

# Colors untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Growmon Integration Tests Runner${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter tidak ditemukan. Install Flutter terlebih dahulu.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Flutter ditemukan: $(flutter --version | head -n 1)${NC}"

# Get test file argument (optional)
TEST_FILE=${1:-"integration_test"}
DEVICE_ID=${2:-""}

# Check if device is connected
echo ""
echo -e "${YELLOW}📱 Checking connected devices...${NC}"
flutter devices

if [ -z "$DEVICE_ID" ]; then
    echo ""
    echo -e "${YELLOW}⚠️  Device ID tidak dispesifikasikan. Menggunakan device default.${NC}"
else
    echo ""
    echo -e "${GREEN}✓ Menggunakan device: $DEVICE_ID${NC}"
fi

# Clean and get dependencies
echo ""
echo -e "${YELLOW}📦 Getting dependencies...${NC}"
flutter pub get

# Run integration tests
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Running Integration Tests${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

if [ -z "$DEVICE_ID" ]; then
    flutter test $TEST_FILE --verbose
else
    flutter test $TEST_FILE --device-id=$DEVICE_ID --verbose
fi

# Check exit code
if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  ✅ All Tests PASSED${NC}"
    echo -e "${GREEN}========================================${NC}"
else
    echo ""
    echo -e "${RED}========================================${NC}"
    echo -e "${RED}  ❌ Some Tests FAILED${NC}"
    echo -e "${RED}========================================${NC}"
    exit 1
fi
