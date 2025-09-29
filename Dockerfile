# ---------
# Etapa 1: construir todos los módulos con Maven
FROM maven:3.9.6-eclipse-temurin-21 AS builder
WORKDIR /app
COPY . .
RUN mvn clean package -DskipTests

# ---------
# Etapa 2: imágenes por servicio

FROM eclipse-temurin:21-jre AS productservice
WORKDIR /app
COPY --from=builder /app/microservicios/productservice/target/productservice-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8081
ENTRYPOINT ["java","-jar","app.jar"]

FROM eclipse-temurin:21-jre AS orderservice
WORKDIR /app
COPY --from=builder /app/microservicios/orderservice/target/orderservice-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8082
ENTRYPOINT ["java","-jar","app.jar"]

FROM eclipse-temurin:21-jre AS inventoryservice
WORKDIR /app
COPY --from=builder /app/microservicios/inventoryservice/target/inventoryservice-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8083
ENTRYPOINT ["java","-jar","app.jar"]