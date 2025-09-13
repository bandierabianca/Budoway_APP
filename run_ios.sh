#!/bin/bash

# Script per avviare Flutter su iPhone 16 Pro

SIMULATOR_NAME="iPhone 16 Pro"

echo "Booting simulator $SIMULATOR_NAME..."
xcrun simctl boot "$SIMULATOR_NAME"

echo "Opening Simulator app..."
open -a Simulator

echo "Waiting 5 seconds for simulator to be ready..."
sleep 5

echo "Launching Flutter app on $SIMULATOR_NAME..."
flutter run -d "$SIMULATOR_NAME"
