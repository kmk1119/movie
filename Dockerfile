# ---- 1단계: jar 빌드 (PC에 JDK가 없어도 됩니다) ----
FROM eclipse-temurin:21-jdk AS build
WORKDIR /src
COPY gradlew settings.gradle build.gradle ./
COPY gradle gradle
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew && ./gradlew --no-daemon dependencies > /dev/null
COPY src src
RUN ./gradlew --no-daemon bootJar -x test

# ---- 2단계: 실행 이미지 ----
FROM eclipse-temurin:21-jre
# 헬스체크용 curl
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /src/build/libs/movie-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8080
# exec 형식: java가 PID 1이 되어 docker stop의 SIGTERM을 직접 받습니다 (graceful shutdown 동작 조건)
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
