# QR-Based Attendance System

This repository hosts the full stack for a QR-driven attendance solution:

- `eAttendance/` – Spring Boot backend with MySQL persistence
- `eattendance_faculty/` – Flutter app for faculty to generate and manage QR sessions
- `eattendance_student/` – Flutter app for students to scan QR codes and record attendance

The instructions below assume you are preparing a fresh laptop/desktop to run the project end to end.

## 1. Prerequisites

- Git
- Docker Desktop (or another Docker engine)
- Java runtime (for `java -version` check; the container image bundles JDK 17, but the wrapper verifies availability)
- Optional but recommended: Flutter SDK + platform toolchains if you plan to build the mobile apps locally
- A shell capable of running bash scripts (e.g., Git Bash or WSL on Windows)

Before continuing, open a terminal and run `docker info`; it must succeed or the setup will fail.

## 2. Clone The Repository

```bash
git clone https://github.com/Arstat/QR-Based-Attendances.git
cd QR-Based-Attendances
```

All subsequent commands assume you stay in this directory.

## 3. One-Command Environment Setup

We provide `setup.sh` to automate the backend build and database provisioning. Run it from Git Bash/WSL/macOS/Linux:

```bash
bash setup.sh
```

What the script does:

- Validates that `docker` and `java` are reachable
- Creates or reuses a Dockerized MySQL 8.0 container named `eattendance-mysql`
- Waits until the database is ready to accept connections
- Executes `./eAttendance/mvnw -B clean verify` to compile and test the Spring Boot service
- Runs `flutter pub get` inside both Flutter apps when `flutter` is available on PATH

Environment variables you can override before running the script (defaults shown):

- `MYSQL_ROOT_PASSWORD=0000`
- `MYSQL_DATABASE=attendance_system`

Example override:

```bash
MYSQL_ROOT_PASSWORD=secret MYSQL_DATABASE=attendance bash setup.sh
```

If you do not want Docker, skip the script and follow the manual steps in the next section.

## 4. Manual Setup (Alternative)

1. Install MySQL 8 locally or provision a remote instance.
2. Create a database named `attendance_system` (or adjust `spring.datasource.*` in `eAttendance/src/main/resources/application.properties`).
3. Ensure the credentials in `application.properties` or `secrets.properties` match your database.
4. From `eAttendance/`, run `mvnw.cmd` on Windows or `./mvnw` elsewhere:

  ```bash
  ./mvnw clean verify
  ```

5. Install the Flutter SDK and platform dependencies, then run `flutter pub get` inside both `eattendance_faculty/` and `eattendance_student/`.

## 5. Running The Services

### Backend API

```bash
cd eAttendance
./mvnw spring-boot:run
```

The service listens on port `8080`. Update `application.properties` if you need a different port or database connection string.

### Faculty Flutter App

```bash
cd ../eattendance_faculty
flutter pub get
flutter run
```

Pick an emulator or connected device when prompted.

### Student Flutter App

```bash
cd ../eattendance_student
flutter pub get
flutter run
```

Each app may require Firebase configuration, native signing keys, or platform secrets. Add those files to the appropriate directories (`android/app`, `ios/Runner`, etc.) before building release versions.

## 6. Configuration Notes

- The backend loads `secrets.properties` from `eAttendance/src/main/resources/` if present; use it for private overrides (${...}).
- `spring.jpa.hibernate.ddl-auto=update` manages schema changes automatically. Switch to `validate` in production to prevent accidental schema edits.
- Spring Security and JWT filters require matching client configuration; consult the controller and repository packages under `eAttendance/src/main/java` for API usage details.

## 7. Verifying The Installation

- Run `./eAttendance/mvnw test` to ensure backend unit tests pass.
- Execute `flutter test` in each Flutter project to validate widget tests.
- Use Postman or curl to hit `http://localhost:8080/api/...` endpoints after the backend starts; confirm responses and database writes.
- Check the MySQL container logs with `docker logs eattendance-mysql` if the backend cannot connect.

## 8. Troubleshooting

- Docker issues: restart Docker Desktop, then rerun `bash setup.sh`.
- Port conflicts: stop other MySQL instances listening on `3306`, or change the published port in `setup.sh` and `application.properties`.
- Build failures: delete `eAttendance/target/` and rerun `./mvnw clean verify` for a clean state.
- Flutter doctor warnings: run `flutter doctor` and resolve platform-specific tooling issues (Android SDK, Xcode, etc.).

## 9. Contributing

Pull requests are welcome. Review the [CONTRIBUTING.md](CONTRIBUTING.md) file for coding standards and submission guidelines.

---

Need help? Open an issue or reach out through the repository discussions. Happy coding!
