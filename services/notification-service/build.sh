#!/bin/bash
set -e

echo "Building Java notification service..."

# Create target directory
mkdir -p target

# Build with Maven (if available) or create a simple JAR
if command -v mvn &> /dev/null; then
    mvn clean package -DskipTests
else
    echo "Maven not found, creating simple JAR structure..."
    # Create a basic JAR structure for Docker build
    mkdir -p target/classes
    find src/main/java -name "*.java" -exec javac -cp ".:target/classes" -d target/classes {} \;
    cd target/classes
    jar cf ../notification-service-1.0.jar .
    cd ../..
fi

echo "Build complete!"