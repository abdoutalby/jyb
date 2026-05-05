# ==================== BUILD STAGE ====================
FROM maven:3.9.6-eclipse-temurin-21-alpine AS builder

WORKDIR /app

# Copy only pom.xml first – leverage Docker cache for dependencies
COPY pom.xml .

# Download all dependencies (optional but speeds up subsequent builds)
RUN mvn dependency:go-offline -B

# Copy the rest of the source code
COPY src ./src

# Build the application (skip tests for faster builds – run tests separately)
# The build will stop immediately if any error occurs
RUN mvn clean package -DskipTests -B

# ==================== RUNTIME STAGE ====================
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Create a non‑root user to run the application (security best practice)
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copy the built JAR from the builder stage
COPY --from=builder /app/target/*.jar app.jar

# Change ownership to the non‑root user
RUN chown appuser:appgroup app.jar

# Switch to non‑root user
USER appuser

# Expose the application port (adjust if your app uses a different port)
EXPOSE 8080

# Start the application
ENTRYPOINT ["java", "-jar", "app.jar"]