# Fashion E-commerce Platform (Servlet/JSP)

A full-stack fashion e-commerce web application built with Java Servlet/JSP, SQL Server, and Tomcat. The system supports customer shopping flows, admin operations, and AI-assisted product support.

## Table of Contents

- [1. Project Overview](#1-project-overview)
- [2. Highlights](#2-highlights)
- [3. Technology Stack](#3-technology-stack)
- [4. Architecture](#4-architecture)
- [5. Feature Set](#5-feature-set)
- [6. Prerequisites](#6-prerequisites)
- [7. Local Installation and Setup](#7-local-installation-and-setup)
- [8. Build and Run](#8-build-and-run)
- [9. set vs setx (Important)](#9-set-vs-setx-important)
- [10. Project Structure](#10-project-structure)
- [11. Configuration Guide](#11-configuration-guide)
- [12. Troubleshooting](#12-troubleshooting)
- [13. Future Improvements](#13-future-improvements)

## 1. Project Overview

This project is a multi-role fashion e-commerce platform with:

- Customer-facing shopping experience (catalog, cart, checkout, order tracking)
- Admin dashboard for managing users, products, orders, and metrics
- Email-based account verification and notifications
- AI chatbot integration for support/product guidance

The codebase follows an MVC-style servlet architecture using JSP views and DAO-based database access.

## 2. Highlights

- End-to-end shopping flow: product browsing, variant selection, cart, and checkout
- Order handling with stored procedures for consistency
- Admin modules for catalog, user, and order operations
- Role-aware access patterns and activity logging support
- Gmail SMTP integration for verification and notification emails
- Google Gemini API integration for chatbot assistance

## 3. Technology Stack

### Backend

- Java 17
- Jakarta Servlet API (Tomcat/Jakarta EE web profile)
- JSP + JSTL
- JDBC + DAO pattern
- Apache Ant build system (NetBeans project)

### Frontend

- JSP pages
- HTML/CSS
- Vanilla JavaScript

### Data and Integrations

- Microsoft SQL Server (JDBC driver)
- Jakarta Mail (SMTP email)
- Jackson (JSON processing)
- Google Gemini API (chatbot)

### Runtime

- Apache Tomcat 10.x

## 4. Architecture

The application is organized into layered modules:

- `controller/`: Servlet controllers handling routing and HTTP request flow
- `service/`: Business logic and coordination
- `DAO/`: Data access classes for SQL operations
- `model/`: DTO/domain model objects
- `util/`: Utilities (email, hashing, text handling)
- `filter/`: Request filtering/routing behavior
- `web/jsp/`: JSP views
- `DATABASE/`: SQL scripts for schema, constraints, data, and procedures

Request flow:

1. Client sends request
2. Servlet controller handles validation and orchestration
3. DAO layer executes SQL Server operations
4. Controller forwards data to JSP view for rendering

## 5. Feature Set

### Customer Features

- Register, login, email verification, forgot password
- Product listing and product details
- Variant-aware selection (size/color)
- Shopping cart and checkout
- Order history and order actions
- User profile management

### Admin Features

- Dashboard and revenue-related data endpoints
- User management
- Product management and category management
- Order operations
- System log viewer

### Smart/AI Features

- Gemini-powered chatbot
- Smart product search and suggestion endpoints

## 6. Prerequisites

Install these locally before running:

- JDK 17+
- Apache Tomcat 10.x
- Microsoft SQL Server (local or reachable instance)
- Apache Ant (if building from command line)
- SQL Server Management Studio (recommended)

External services:

- Gmail account with App Password for SMTP
- Google Gemini API key

## 7. Local Installation and Setup

## 7.1 Clone/Open Project

Open this repository in your IDE (NetBeans is recommended for this project layout) or in VS Code.

## 7.2 VS Code Setup (Recommended)

1. Install extensions:
	- Extension Pack for Java
	- Community Server Connectors
	- SQL Server (mssql)
2. Open the workspace root folder: `Fashion_Ecommerce_Project`.
3. Configure Java classpath/source path if needed in `.vscode/settings.json`.
4. Add Tomcat 10.x in Community Server Connectors and point to your Tomcat home directory.

## 7.3 Create Local Secret File (.env)

Create `.env` from `.env.example` at repository root:

```bash
copy .env.example .env
```

Fill values in `.env`:

```dotenv
PRJ301_GEMINI_API_KEY=YOUR_GEMINI_API_KEY
PRJ301_MAIL_FROM_EMAIL=your-email@gmail.com
PRJ301_MAIL_APP_PASSWORD=your-16-char-google-app-password (no space)
```

Important:

- `.env` is ignored by git and must never be committed.
- The application reads secrets from environment variables (`PRJ301_GEMINI_API_KEY`, `PRJ301_MAIL_FROM_EMAIL`, `PRJ301_MAIL_APP_PASSWORD`).
- For Community Server Connector, make sure Tomcat process receives these variables from environment.

## 7.4 Initialize Database

Run scripts in this exact order:

1. `DATABASE/1_Create_merged.sql`
2. `DATABASE/2_Constraints.sql`
3. `DATABASE/3.Insert Final.sql`
4. `DATABASE/4_hash.sql`
5. `DATABASE/5_Procedure.sql`

This sequence sets up schema, constraints, sample data, hashing logic, and stored procedures.

## 7.5 Configure Database

Edit file:

- `Web_Project4/web/WEB-INF/ConnectDB.properties`

Example format:

```properties
url=jdbc:sqlserver://localhost:1433;databaseName=Fashion;trustServerCertificate=true
userID=YOUR_SQL_USER
password=YOUR_SQL_PASSWORD
```

Note:

- Keep DB URL/user/password here for local setup.
- Gemini key should be provided through environment variable first (`PRJ301_GEMINI_API_KEY`).
- Do not commit real credentials/API keys.

## 7.5 Configure Email (Gmail SMTP)

Edit file:

- `Web_Project4/src/main/java/util/EmailUtil.java`

Set sender email and app password through environment variables:

```java
PRJ301_MAIL_FROM_EMAIL=your-email@gmail.com
PRJ301_MAIL_APP_PASSWORD=your-google-app-password
```

How to get app password:

1. Enable 2-Step Verification in your Google account.
2. Create an App Password for Mail.
3. Put the generated app password into `PRJ301_MAIL_APP_PASSWORD`.

## 8. Build and Run

## 8.1 Build WAR with Ant

From repository root:

```bash
"D:\\Hieu\\apache-ant-1.10.17\\bin\\ant.bat" -f D:\\Hieu\\Fashion_Ecommerce_Project\\Web_Project4\\build.xml clean dist
```

Build output WAR:

- `Web_Project4/dist/Fashion_Ecommerce_Project.war`

## 8.2 Run with Community Server Connector (VS Code)

1. Stop Tomcat in Server Connector.
2. Remove old deployables (especially old `Web_Project4.war` if still listed).
3. Deploy `Web_Project4/dist/Fashion_Ecommerce_Project.war`.
4. Start Tomcat.
5. Open:
	- `http://localhost:8080/Fashion_Ecommerce_Project/`

## 8.3 NetBeans Flow (Alternative)

1. Open `Web_Project4` project.
2. Configure Tomcat server in IDE.
3. Clean and Build project.
4. Run project.

## 8.4 Command Line Flow (Ant + Tomcat)

From repository root:

```bash
cd Web_Project4
ant clean dist
```

Build output WAR:

- `Web_Project4/dist/Fashion_Ecommerce_Project.war`

Deploy WAR to Tomcat `webapps` directory, then start Tomcat.

Application context path is configured as:

- `/Fashion_Ecommerce_Project`

Open in browser:

- `http://localhost:8080/Fashion_Ecommerce_Project/`

## 9. set vs setx (Important)

When running Tomcat via Community Server Connector, environment variables must exist in the VS Code process that launches the server.

- `set VAR=value`
	- Temporary for the current CMD session only.
	- Recommended when you run: `set ...` then `code .` from that same CMD.
- `setx VAR "value"`
	- Persistent in Windows environment (new sessions only).
	- You must reopen VS Code after using `setx`.

Example temporary workflow (recommended for local testing):

```cmd
set PRJ301_GEMINI_API_KEY=YOUR_GEMINI_KEY
set PRJ301_MAIL_FROM_EMAIL=your-email@gmail.com
set PRJ301_MAIL_APP_PASSWORD=your-app-password
code D:\Hieu\Fashion_Ecommerce_Project
```

## 10. Project Structure

```text
Fashion_Ecommerce_Project/
|- DATABASE/
|  |- 1_Create_merged.sql
|  |- 2_Constraints.sql
|  |- 3.Insert Final.sql
|  |- 4_hash.sql
|  |- 5_Procedure.sql
|  `- test_MultipleThread/
`- Web_Project4/
	|- build.xml
	|- nbproject/
	|- lib/
	|- src/main/java/
	|  |- controller/
	|  |- DAO/
	|  |- service/
	|  |- model/
	|  |- util/
	|  |- filter/
	|  `- listener/
	`- web/
		|- jsp/
		|- css/
		|- js/
		|- img/
		|- WEB-INF/
		`- META-INF/
```

## 11. Configuration Guide

Key runtime config files:

- `Web_Project4/web/WEB-INF/ConnectDB.properties`: DB connection
- `Web_Project4/src/main/java/util/EmailUtil.java`: SMTP sender credentials
- `Web_Project4/web/META-INF/context.xml`: Tomcat context path (`/Fashion_Ecommerce_Project`)
- `Web_Project4/web/WEB-INF/web.xml`: web app configuration and welcome setup

Security recommendation:

- Replace any exposed secrets immediately.
- Use environment variables or secret managers for production.
- Keep local credential files out of version control where possible.

## 12. Troubleshooting

### Cannot connect to SQL Server

- Verify SQL Server is running and accessible at configured host/port.
- Re-check `url`, `userID`, and `password` in `ConnectDB.properties`.
- Confirm database `Fashion` exists and scripts were executed in order.

### Email not sending

- Confirm Gmail 2-Step Verification is enabled.
- Re-generate App Password and verify `PRJ301_MAIL_FROM_EMAIL` and `PRJ301_MAIL_APP_PASSWORD` are available in the Tomcat process.
- Check SMTP/network restrictions on your machine.

### Chatbot fails

- Verify `PRJ301_GEMINI_API_KEY` is valid.
- Ensure outbound internet access to Gemini API endpoints.

### 404 on `/Fashion_Ecommerce_Project`

- Confirm WAR deployed successfully in Tomcat `webapps`.
- Check context path in `META-INF/context.xml`.
- Review Tomcat logs for deployment errors.

## 13. Future Improvements

- Add Docker/Docker Compose for one-command local setup
- Introduce CI/CD pipeline for automated build and deployment
- Move credentials to environment-based secure configuration
- Add automated tests (unit/integration) for critical business flows
- Improve observability and centralized logging
