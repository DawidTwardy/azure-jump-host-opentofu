#!/bin/bash

# Load environment variables from .env file
if [ -f ".env" ]; then
    echo "Loading configuration from .env file..."
    set -a
    source .env
    set +a
else
    echo "Warning: .env file not found. Using environment variables."
fi

# Validate required variables
if [ -z "$ARM_SUBSCRIPTION_ID" ]; then
    echo "Error: ARM_SUBSCRIPTION_ID not set"
    exit 1
fi

if [ -z "$RESOURCE_GROUP_NAME" ]; then
    echo "Error: RESOURCE_GROUP_NAME not set"
    exit 1
fi

if [ -z "$GALLERY_NAME" ]; then
    echo "Error: GALLERY_NAME not set"
    exit 1
fi

if [ -z "$IMAGE_NAME" ]; then
    echo "Error: IMAGE_NAME not set"
    exit 1
fi

echo "Configuration loaded:"
echo "  Subscription: $ARM_SUBSCRIPTION_ID"
echo "  Resource Group: $RESOURCE_GROUP_NAME"
echo "  Gallery: $GALLERY_NAME"
echo "  Image: $IMAGE_NAME"
echo ""

# Check if Shared Image Gallery exists, create if not
echo "Checking Shared Image Gallery..."
if ! az sig show --gallery-name "$GALLERY_NAME" --resource-group "$RESOURCE_GROUP_NAME" --subscription "$ARM_SUBSCRIPTION_ID" &>/dev/null; then
  echo "Creating Shared Image Gallery: $GALLERY_NAME"
  az sig create \
    --gallery-name "$GALLERY_NAME" \
    --resource-group "$RESOURCE_GROUP_NAME" \
    --subscription "$ARM_SUBSCRIPTION_ID" \
    --location "$LOCATION" \
    --description "Shared Image Gallery for lab images" \
    --output none
else
  echo "Shared Image Gallery already exists"
fi

# Check if image definition exists, create if not
if ! az sig image-definition show \
  --gallery-name "$GALLERY_NAME" \
  --gallery-image-definition "$IMAGE_NAME" \
  --resource-group "$RESOURCE_GROUP_NAME" \
  --subscription "$ARM_SUBSCRIPTION_ID" &>/dev/null; then
  echo "Creating image definition: $IMAGE_NAME"
  az sig image-definition create \
    --gallery-name "$GALLERY_NAME" \
    --gallery-image-definition "$IMAGE_NAME" \
    --resource-group "$RESOURCE_GROUP_NAME" \
    --subscription "$ARM_SUBSCRIPTION_ID" \
    --location "$LOCATION" \
    --os-type Linux \
    --publisher "azpkbc" \
    --offer "jump-host" \
    --sku "latest" \
    --os-state generalized \
    --hyper-v-generation V2 \
    --features SecurityType=TrustedLaunch \
    --output none
else
  echo "Image definition already exists"
fi

# Get the latest image version from Azure Shared Image Gallery
echo "Getting latest image version..."
LATEST_VERSION=$(az sig image-version list \
  --gallery-name "$GALLERY_NAME" \
  --gallery-image-definition "$IMAGE_NAME" \
  --resource-group "$RESOURCE_GROUP_NAME" \
  --subscription "$ARM_SUBSCRIPTION_ID" \
  --query "sort_by(@, &name)[-1].name" \
  --output tsv 2>/dev/null || echo "")

# Handle version incrementing
if [ -z "$LATEST_VERSION" ] || [ "$LATEST_VERSION" = "null" ]; then
  # No existing versions, start with 1.0.0
  NEW_VERSION="1.0.0"
  echo "No existing versions found, starting with: $NEW_VERSION"
else
  # Parse and increment the patch version
  IFS='.' read -r MAJOR MINOR PATCH <<< "$LATEST_VERSION"
  if [ -z "$PATCH" ]; then
    PATCH=0
  fi
  NEW_PATCH=$((PATCH + 1))
  NEW_VERSION="$MAJOR.$MINOR.$NEW_PATCH"
fi

echo "New version: $NEW_VERSION"

# Build Packer variables from environment
PACKER_VARS=""
PACKER_VARS="$PACKER_VARS -var subscription_id=$ARM_SUBSCRIPTION_ID"
PACKER_VARS="$PACKER_VARS -var resource_group_name=$RESOURCE_GROUP_NAME"
PACKER_VARS="$PACKER_VARS -var location=$LOCATION"
PACKER_VARS="$PACKER_VARS -var vm_prefix=$VM_PREFIX"
PACKER_VARS="$PACKER_VARS -var vm_size=$VM_SIZE"
PACKER_VARS="$PACKER_VARS -var gallery_name=$GALLERY_NAME"
PACKER_VARS="$PACKER_VARS -var image_name=$IMAGE_NAME"
PACKER_VARS="$PACKER_VARS -var image_version=$NEW_VERSION"

# Run Packer with the new version
echo "Initializing Packer..."
packer init jump-host.pkr.hcl

echo "Running Packer build..."
echo "packer build -force $PACKER_VARS jump-host.pkr.hcl"

# Record start time for duration calculation
START_TIME=$(date +%s)

packer build -force $PACKER_VARS jump-host.pkr.hcl

# Calculate build duration
END_TIME=$(date +%s)
BUILD_DURATION=$((END_TIME - START_TIME))

# Check if build was successful
if [ $? -ne 0 ]; then
    echo "Error: Packer build failed"
    exit 1
fi


# Upewnij się, że masz tę wersję dla MINGW64
END_DATE=$(date -d "+${END_OF_LIFE_MONTHS:-6} months" +%Y-%m-%dT%H:%M:%SZ)

# Update image version with end of life date and recommended specs
echo "Updating image version metadata..."
az sig image-version update \
  --gallery-name "$GALLERY_NAME" \
  --gallery-image-definition "$IMAGE_NAME" \
  --gallery-image-version "$NEW_VERSION" \
  --resource-group "$RESOURCE_GROUP_NAME" \
  --subscription "$ARM_SUBSCRIPTION_ID" \
  --set publishingProfile.endOfLifeDate=$END_DATE \
  --output none

echo "✅ Image build completed successfully!"
echo "   Version: $NEW_VERSION"
echo "   End-of-life date: $END_DATE"
echo "   Gallery: $GALLERY_NAME"
echo "   Image: $IMAGE_NAME"
echo "   Build duration: ${BUILD_DURATION} seconds"
