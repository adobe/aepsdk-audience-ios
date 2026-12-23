#!/usr/bin/env bash

set -e

NC='\033[0m'
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'

echo "Target version - ${BLUE}$1${NC}"
echo "------------------AEPAudience-------------------"
SOURCE_CODE_VERSION_IN_AEPAudience=$(cat ./AEPAudience/Sources/AudienceConstants.swift | egrep '\s*EXTENSION_VERSION\s*=\s*\"(.*)\"' | ruby -e "puts gets.scan(/\"(.*)\"/)[0] " | tr -d '"')
echo "Source code version - ${BLUE}${SOURCE_CODE_VERSION_IN_AEPAudience}${NC}"

MARKETING_VERSIONS_IN_AEPAudience=$(grep -E "MARKETING_VERSION = " ./AEPAudience.xcodeproj/project.pbxproj | sed -E "s/.*= (.*);/\1/" | sort -u | tr "\n" " " | xargs)
echo "Framework project version - ${BLUE}${MARKETING_VERSIONS_IN_AEPAudience}${NC}"

if [[ "$1" == "$SOURCE_CODE_VERSION_IN_AEPAudience" ]] && [[ "$1" == "$MARKETING_VERSIONS_IN_AEPAudience" ]]; then
    echo "${GREEN}Pass!${NC}"
else
    echo "${RED}[Error]${NC} Version do not match!"
    exit -1
fi
