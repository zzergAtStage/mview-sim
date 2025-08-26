# MV Simulator

A simple web application that simulates basic document viewing functionality with Oracle DB backend and MinIO storage.

> **Security Notice**: This application is a simulation/prototype and does not implement full security measures. It should not be used in production environments without proper security hardening and review.

## Overview

This application provides:
- Document listing with metadata (invoice number, supplier, status, etc.)
- Document viewing with page navigation
- Integration with Oracle DB for document metadata
- MinIO S3-compatible storage for document content
- WildFly application server deployment

## Prerequisites

- Docker and Docker Compose
- Java 8 JDK
- Maven 3.8+
- Oracle Database 21c client (if connecting directly)

## Quick Start

1. Copy `.env.example` to `.env` and adjust passwords if needed
```text
ORACLE_PASSWORD=SecretPwd1!
MVOWNER_PASSWORD=SecretPwd1!
MINIO_ROOT_USER=admin
MINIO_ROOT_PASSWORD=AdminSecret1!
KC_ADMIN=admin
KC_PASSWORD=AdminSecret1!
```

2. Start the infrastructure:
```bash
docker-compose up -d
```

This will start:
- Oracle XE database (port 1521)
- MinIO storage (ports 9000/9001) 
- WildFly server (port 8080)
- Keycloak identity provider (port 8081)
- MailHog SMTP server (ports 1025/8025)

3. Build and deploy the application:
```bash
mvn clean package wildfly:deploy
```

4. Access the application at: http://localhost:8080/mv-sim

## Development

### Project Structure
```
├── src/
│   └── main/
│       ├── java/            # Java source files
│       └── webapp/         # Web resources
├── wildfly/               # WildFly config & deployment
├── db/                    # Database init scripts
└── docker-compose.yml    # Container orchestration
```

### Key Components

- `HomeServlet` - Document listing page
- `ViewServlet` - Document viewer page 
- `Db` - Database access layer
- `MinioSupport` - S3 storage integration

### Building

```bash
mvn clean package
```

The WAR file is created in `target/mv-sim.war`

### Debug Support

Java remote debugging is available on port 8787.

VS Code launch configurations are provided for:
- Docker container builds
- Remote debugging

## License

Proprietary software. All rights reserved.
