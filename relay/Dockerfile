FROM gradle:9.5-jdk17 AS build
WORKDIR /app
COPY --chown=gradle:gradle . .
RUN gradle installDist --no-daemon

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/build/install/aid-relay/ .
ENV PORT=8080
ENV HOST=0.0.0.0
EXPOSE 8080
CMD ["bin/aid-relay"]
