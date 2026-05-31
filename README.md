# BankSphere - Full-Stack Banking Application

Welcome to **BankSphere**, a modern, end-to-end full-stack banking ecosystem. This repository combines a highly scalable, microservice-based backend architecture with a premium native iOS frontend application.

---

## 📁 Repository Structure

This repository is organized into two primary sections:

```text
BankSphere/
├── backend/          # Microservices-based banking backend (Spring Boot / Java)
└── frontend/         # Native iOS mobile client (SwiftUI / XcodeGen)
```

- **`backend/`**: A collection of specialized microservices handling key banking domains (accounts, authentication, transactions, cards, KYC, and service discovery).
- **`frontend/`**: A native Swift/SwiftUI iOS application designed with modern UI standards, supporting biometric authentication, transfers, account management, and real-time updates.

---

## ⚙️ Backend Setup & Run Guide

The backend is built as a set of Java Spring Boot microservices registered with a Netflix Eureka Discovery Server (Service Registry) and exposed via an API Gateway.

### Prerequisites
- **Java JDK 17 or higher**
- **Maven 3.8+**
- **Docker & Docker Compose**

### Microservices Catalog
| Service Name | Port | Description |
| :--- | :--- | :--- |
| `service-registry` | `8761` | Eureka Discovery Server for microservice registration |
| `ApiGateway` | `8090` | Routing gateway that exposes services to the frontend |
| `authService` | `8080` | Handles user authentication, token generation, and notifications |
| `CustomerService` | `8081` | Manages customer registration, profiles, and basic info |
| `AccountService` | `8082` | Handles checking/savings accounts, deposits, and withdrawals |
| `TransactionService` | `8083` | Coordinates funds transfers and keeps historical transaction records |
| `CardService` | `8084` | Manages card request generation, PIN updates, and card blocking |
| `KycService` | `8085` | Handles verification workflows using PAN/Aadhar documents |

### Getting Started (Backend)

1. **Navigate to the backend folder**:
   ```bash
   cd backend
   ```

2. **Build all microservices**:
   Use Maven to clean build and package all services:
   ```bash
   mvn clean install
   ```

3. **Run with Docker Compose**:
   Bring up all services (database and microservices) together:
   ```bash
   docker-compose up --build
   ```

4. **Verify running services**:
   - Eureka dashboard will be available at: [http://localhost:8761](http://localhost:8761)
   - The primary gateway entrypoint will run on: `http://localhost:8090`

---

## 📱 Frontend iOS Setup & Run Guide

The frontend is a premium native iOS app written in Swift and SwiftUI, styled with modern typography, smooth micro-animations, and glassmorphism elements.

### Prerequisites
- **macOS** with **Xcode 15+**
- **XcodeGen** (utility to generate Xcode project files from `project.yml`)
  *Install via Homebrew:* `brew install xcodegen`

### Getting Started (Frontend)

1. **Navigate to the frontend folder**:
   ```bash
   cd frontend
   ```

2. **Generate the Xcode project**:
   Since the project configuration is managed via `project.yml`, run XcodeGen to generate the `.xcodeproj` file:
   ```bash
   xcodegen generate
   ```

3. **Open the project in Xcode**:
   ```bash
   open BankSphere.xcodeproj
   ```

4. **Run the app**:
   - Ensure the iOS Simulator or your physical device target is selected in Xcode.
   - Run the project using **Cmd + R** or clicking the Play button.

### API Integration Note
The iOS app connects to the API Gateway at `http://localhost:8090`. Ensure the backend microservices (specifically `ApiGateway` and its downstream services) are running locally before attempting to log in, register, or perform transactions in the app.

---

## 🛠️ Combined Stack Flow

```mermaid
graph TD
    Client[SwiftUI iOS App] -->|HTTP Requests| Gateway[ApiGateway: 8090]
    Gateway -->|Routes| Eureka{Service Registry: 8761}
    Gateway --> Auth[authService: 8080]
    Gateway --> Cust[CustomerService: 8081]
    Gateway --> Acc[AccountService: 8082]
    Gateway --> Tx[TransactionService: 8083]
    Gateway --> Card[CardService: 8084]
    Gateway --> KYC[KycService: 8085]
```
