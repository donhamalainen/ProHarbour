# ProHarbour

Updated_at: 2026-03-17

## Architecture Overview

ProHarbour is organized as a multi-project Delphi solution:

1. `ProHarbourFMX` (desktop client, FMX)
2. `ProHarbourWebServer` (REST API host, WebBroker + Indy)
3. `ProHarbourBusinessLayer` (business logic library)
4. `ProHarbourDataLayer` (data access library)

High-level flow:

```
FMX Client (UI)
        -> WebBroker REST API
                -> Business Layer (UserManager, RoleManager)
                        -> Data Layer (UserDataAccess, RoleDataAccess)
                                -> PostgreSQL (FireDAC)
```

## Main Projects

### ProHarbourFMX

- Entry point: `ProHarbourFMX.dpr`
- Login form: `MainFormFMX.pas`
- Main shell/dashboard: `firstScreenFMX.pas`
- Frames:
  - `UserManagementFrame.pas`
  - `RoleManagementFrame.pas`
  - `MasterDataFrame.pas`
- Dialog forms:
  - `AddUserFormFMX.pas`
  - `AddRoleFormFMX.pas`
- Session state: `UserSessionFMX.pas`

### ProHarbourWebServer

- Entry point: `ProHarbourWebServer.dpr`
- Host UI: `WebBroker.pas`
- REST module: `WebModuleUnit1.pas`
- Endpoints (implemented in web actions):
  - `POST /login`
  - `GET /users`
  - `POST /users/add`
  - `PUT /users`
  - `DELETE /users/{id}`
  - `GET /roles`
  - `POST /roles`
  - `PUT /roles`
  - `DELETE /roles/{id}`

### ProHarbourBusinessLayer

- Entry point: `ProHarbourBusinessLayer.dpr`
- User domain logic: `UserManager.pas`
- Role domain logic: `RoleManager.pas`

### ProHarbourDataLayer

- Entry point: `ProHarbourDataLayer.dpr`
- DB connection management: `DatabaseConnection.pas`
- User persistence: `UserDataAccess.pas`
- Role persistence: `RoleDataAccess.pas`

## Database

- Provider: PostgreSQL
- Access library: FireDAC (`TFDConnection`, `TFDQuery`)
- Connection class: `TDatabaseConnection` in `DatabaseConnection.pas`

Default connection currently initializes to:

- Host: `localhost`
- Port: `5433`
- Database: `ProHarbourDB`

## Repository Layout (current)

```
ProHarbour/
├── ProHarbourFMX.dpr
├── ProHarbourWebServer.dpr
├── ProHarbourBusinessLayer.dpr
├── ProHarbourDataLayer.dpr
├── MainFormFMX.pas
├── firstScreenFMX.pas
├── UserManagementFrame.pas
├── RoleManagementFrame.pas
├── MasterDataFrame.pas
├── AddUserFormFMX.pas
├── AddRoleFormFMX.pas
├── UserSessionFMX.pas
├── WebBroker.pas
├── WebModuleUnit1.pas
├── UserManager.pas
├── RoleManager.pas
├── DatabaseConnection.pas
├── UserDataAccess.pas
├── RoleDataAccess.pas
└── README.md
```

## Build / Run Order (development)

1. Start `ProHarbourWebServer` (REST API host)
2. Start `ProHarbourFMX` (desktop client)
3. Login through FMX client and navigate modules
4. You can run both from one RAD Studio using `ProjectGroup1.groupproj`, or from two separate RAD Studio instances

## How The Application Works (runtime)

1. `ProHarbourWebServer` starts an HTTP server and exposes REST endpoints (for login, users, roles).
2. `ProHarbourFMX` acts as the UI client and calls the REST API at `http://localhost:8080`.
3. On login, FMX sends credentials to `/login` and receives user role and permissions.
4. FMX stores session info in `UserSessionFMX` and uses permissions to control visible/allowed views.
5. When user management or role management actions are done in UI, FMX sends REST requests (`GET/POST/PUT/DELETE`).
6. Web server forwards business operations to `UserManager` and `RoleManager`.
7. Managers use `UserDataAccess` and `RoleDataAccess`, which execute FireDAC SQL operations via `DatabaseConnection`.
8. Data is persisted in PostgreSQL (`ProHarbourDB`), and responses are returned as JSON back to FMX.
