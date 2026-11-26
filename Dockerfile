# ---------- Stage 1: build the jar with Maven ----------
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /src

# 1) Copy pom.xml first and download dependencies (cached if pom.xml didn't change)
COPY pom.xml .
RUN mvn dependency:go-offline -B

# 2) Copy the source code and build
COPY src ./src
RUN mvn package -DskipTests -B

# ---------- Stage 2: run the jar (small image, no Maven, no source) ----------
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /src/target/app.jar app.jar
EXPOSE 8080
CMD ["java", "-jar", "app.jar"]
