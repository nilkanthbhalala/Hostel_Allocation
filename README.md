# Campus Rooms - Student Hostel Room Allocation

Academic ERP use case **7.1**, prepared as an Enterprise Software Development mini project.

## What the application does

An Estate employee signs in with Google and can view every hostel room, add rooms to the inventory, identify occupants, filter and search the list, allocate available rooms, modify or move an allocation, and deallocate a room. A newly added room is available for allocation immediately. A student signs in with a separate Google account and sees only their own allocation.

The application enforces one occupant per room, one room per student, and unique room numbers within each hostel. Invalid requests, duplicate rooms, missing records, access denials, database conflicts, and concurrent updates return clear JSON errors. The room list is paginated, and the frontend provides loading, empty, retry, confirmation, and error states.

## Technology used

| Layer    | Technology                                                              |
| -------- | ----------------------------------------------------------------------- |
| Frontend | React 18, Vite 5, React Router 6, Axios                                 |
| Backend  | Java 17, Spring Boot 3.3, Spring Web, Spring Data JPA, Bean Validation  |
| Security | Spring Security 6, Google OAuth 2.0 / OIDC, session cookies, CSRF, RBAC |
| Database | MySQL 8                                                                 |
| Build    | Maven and npm                                                           |

## Project structure

```text
Student_Hostel_Room_Allocation/
├── backend/                 Spring Boot REST API
├── db/
│   ├── create_hostel.sql    Non-destructive database and table creation
│   ├── alter_hostel.sql     Keys, checks, and indexes
│   └── insert_hostel.sql    Fictional demo records
├── docs/
│   ├── Deliverable_Database_Design.pdf
│   ├── Project_Report.docx
│   ├── hostel_room_class_diagram.png
└── frontend/                React single-page application
```

## Prerequisites

- JDK 17 and Maven
- Node.js 18+ and npm
- MySQL 8.0.16+ (for enforced `CHECK` constraints)
- A Google OAuth web client and two separate Google accounts for Admin and Normal User demos

## Setup

### 1. Configure Google OAuth / Google Auth

1. Open [Google Cloud Console](https://console.cloud.google.com/) and select or create a project.
2. Open **Google Auth Platform** and complete the app branding. For a class demo, keep the audience in **Testing** and add both demo Google accounts as test users. The accounts must also match rows in the local database.
3. Open **Clients**, choose **Create client**, and select **Web application**. Set the authorized JavaScript origin to `http://localhost:5173` and add this exact authorized redirect URI:

   `http://localhost:8080/login/oauth2/code/google`

4. When the console creates the client, copy the **Client ID** and **Client secret** and store them securely; Google notes that the client secret is shown after creation. The app requests only the OIDC identity scopes `openid`, `profile`, and `email`; it does not need a Google API key or a separate Google API to be enabled.
5. Keep both credential values private. Put them in backend environment variables named `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET`; never put the secret in React code, `frontend/.env`, a screenshot, or Git. Google's [web-server OAuth guide](https://developers.google.com/identity/protocols/oauth2/web-server) describes the credential and redirect URI setup.

### 2. Configure and load MySQL

Replace the reserved seed addresses in `db/insert_hostel.sql` with real, separate accounts: one Estate employee email and one student email. Use the same accounts as OAuth test users. The sample includes a non-Estate employee to demonstrate rejection.

From the project root, run the scripts in this order. The schema script skips existing named constraints and indexes. The seed script updates matching student rows and skips duplicate departments, employees, and rooms; it does not remove old rows that are absent from the current seed.

```bash
mysql -u root -p < db/create_hostel.sql
mysql -u root -p < db/alter_hostel.sql
mysql -u root -p < db/insert_hostel.sql
```

Here, `root` is the MySQL login account. The scripts create and select the project database named `hostel_db`; it is separate from the MySQL login. `create_hostel.sql` does not drop or rebuild existing tables. If `hostel_db` contains tables from an older, different schema, use a new empty database for a clean install or migrate those tables before starting the backend. Back up data before any manual reset.

### 3. Start the backend

Set the following variables in the same terminal where you will start the backend (replace the values with your local configuration). These are process environment variables; Spring Boot does not automatically read a `.env` file.

Linux / macOS:

```bash
export GOOGLE_CLIENT_ID="your-google-client-id"
export GOOGLE_CLIENT_SECRET="your-google-client-secret"
export DB_PASSWORD="your-mysql-password"
```

Windows PowerShell:

```powershell
$env:GOOGLE_CLIENT_ID="your-google-client-id"
$env:GOOGLE_CLIENT_SECRET="your-google-client-secret"
$env:DB_PASSWORD="your-mysql-password"
```

Optional variables are `DB_URL` (default `jdbc:mysql://localhost:3306/hostel_db`), `DB_USER` (default `root`), `FRONTEND_URL` (default `http://localhost:5173`), and `ADMIN_DEPARTMENT` (default `Estate`). Then run:

```bash
cd backend
mvn spring-boot:run
```

The API listens on `http://localhost:8080`. Hibernate validates the schema; the SQL files define it. The backend preserves the mixed-case table names (`Departments`, `Employees`, `Students`, and `Hostel`) used by those scripts. On a fresh database, run the scripts in the documented order before starting the backend. If validation still says a table is missing, check that `DB_URL` points to `hostel_db` and inspect the table names with `SHOW TABLES;`.

### 4. Start the frontend

Open a second terminal:

```bash
cd frontend
npm install
npm run dev
```

Open `http://localhost:5173`. The browser must use `localhost` consistently because the session cookie and CORS origin are configured for that host.

## Roles and permissions

Google verifies identity. The backend maps the verified email to the local database:

| Database match            | Role     | Access                                                                           |
| ------------------------- | -------- | -------------------------------------------------------------------------------- |
| Employee in `Estate`      | `ADMIN`  | Room list, filters, add room, student picker, allocate, modify, move, deallocate |
| Student                   | `USER`   | Read-only view of that student's room                                            |
| Employee outside `Estate` | Rejected | No application access                                                            |
| Unknown email             | Rejected | No application access                                                            |

Admin and Normal User must use distinct Google accounts and separate browser profiles during a live demo so their sessions do not overwrite one another.

## Main user flows

**Admin:** sign in → browse rooms → add a room that starts available → allocate it to a student → filter/search the inventory → replace or move an occupant → deallocate with confirmation.

**Normal User:** sign in using a student email → view the assigned hostel, floor, and room. A student without an assignment sees a handled no-room state.

**Exception examples for the demo:** attempt to allocate an occupied room; choose a student who already has a room; use a missing room ID; submit an incomplete request; try the Admin endpoint as a student; or submit a state-changing request without a valid CSRF token. Expected failures return 400, 401, 403, 404, or 409 JSON responses rather than an uncaught server error.

## API overview

| Method   | Endpoint                            | Permission  | Purpose                                             |
| -------- | ----------------------------------- | ----------- | --------------------------------------------------- |
| `GET`    | `/api/auth/me`                      | Signed in   | Current email, display name, and role               |
| `POST`   | `/api/auth/logout`                  | Signed in   | End the session (CSRF required)                     |
| `GET`    | `/api/rooms`                        | Admin       | Filtered, paginated room list                       |
| `POST`   | `/api/rooms`                        | Admin       | Add a room; returns HTTP 201 with an available room |
| `GET`    | `/api/rooms/hostels`                | Admin       | Hostel filter options                               |
| `GET`    | `/api/rooms/floors`                 | Admin       | Floor filter options                                |
| `GET`    | `/api/students/unallocated?search=` | Admin       | Search students without a room                      |
| `POST`   | `/api/rooms/allocate`               | Admin       | Allocate a free room                                |
| `PUT`    | `/api/rooms/modify`                 | Admin       | Replace occupant or move an occupant                |
| `DELETE` | `/api/rooms/{roomId}/allocation`    | Admin       | Deallocate a room                                   |
| `GET`    | `/api/rooms/my-room`                | Normal User | Read the signed-in student's room                   |

### API abstraction and contracts

The React components call `frontend/src/api/hostelApi.js` and `authApi.js` instead of building URLs themselves. `axiosClient.js` centralizes the backend base URL, session cookies, CSRF header, and expired-session redirect. On the server, controllers bind and validate inputs, services enforce allocation rules inside transactions, repositories query persistence, and DTOs keep the JSON contract separate from JPA entities.

Allocation request (`POST /api/rooms/allocate`):

```json
{ "roomId": 2, "studentId": 6 }
```

Create-room request (`POST /api/rooms`):

```json
{ "hostelName": "Lilati Hostel", "floor": 1, "roomNumber": "135" }
```

The endpoint rejects a room number already used in the same hostel with HTTP 409. Successful room creation inserts an unoccupied row into `Hostel`; it does not require a schema migration.

Example response (`201 Created`):

```json
{
  "id": 37,
  "hostelName": "Bhaskara Hostel",
  "floor": 6,
  "roomNumber": "605",
  "status": "AVAILABLE",
  "occupant": null
}
```

Successful room response:

```json
{
  "id": 2,
  "hostelName": "Lilavati Hostel",
  "floor": 1,
  "roomNumber": "102",
  "status": "ALLOCATED",
  "occupant": {
    "studentId": 6,
    "rollNumber": "MT2026065",
    "fullName": "Harsh Patel"
  }
}
```

Errors share a JSON contract containing `timestamp`, `status`, `error`, `message`, and `path`; validation errors may also contain `fieldErrors`. Validation and malformed input return 400, missing records return 404, unauthenticated requests return 401, role or CSRF failures return 403, and allocation or concurrency conflicts return 409. Unexpected failures return a generic 500 message without exposing implementation details.

## Database design

The design includes only the four classes needed for this use case: `Department`, `Employee`, `Student`, and `HostelRoom` (the ERP table is named `Hostel`). The class diagram, object-relational mapping, relational schema, constraints, script organization, and SQL script listings are in the single database design PDF. The editable source is `docs/database_design_source.md`.

After editing that source, regenerate the database PDF with `python3 docs/render_database_design.py`.

The updated report is the editable Word document `docs/Project_Report_Hostel_Room_Allocation.docx`. It includes the problem statement, implemented features and modules, OAuth/RBAC flow, API contracts and error handling, focused database class diagram and design summary, run instructions, and explicit placeholders for the application and API screenshots you will capture. Open the DOCX directly in Google Drive to edit it. The existing project-report PDF and Markdown file are earlier reference versions; `docs/build_project_report_docx.py` regenerates the DOCX and its embedded class diagram. The database design remains available as the separate single-PDF deliverable `docs/Deliverable2_Database_Design.pdf`.

Admin room creation uses the existing `Hostel` table: it inserts a row with `student_id = NULL`, so the room is immediately available. The current schema already contains the required fields and `UNIQUE (name, room_number)` constraint; this feature needs no schema migration. Key rules are enforced in both the application service and schema:

- `Hostel.student_id` is nullable; `NULL` means available.
- `UNIQUE (name, room_number)` prevents duplicate rooms in a hostel.
- `UNIQUE (student_id)` prevents assigning a student to multiple rooms.
- `version` supports optimistic locking for concurrent edits.
- Foreign keys link employees to departments and room occupants to students.

The current demo seed represents 2 departments, 2 employees, 6 students, and 36 rooms (5 allocated and 31 available). `db/` contains the create, alter, and insert scripts plus verification queries in the database design source.

## Assignment criteria map

| Criterion                                               | Where it is addressed                                                                       |
| ------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| Web frontend                                            | `frontend/src/pages`, `frontend/src/components`, `frontend/src/api`                         |
| Layered backend                                         | `backend/src/main/java/com/esd/hostel/controller`, `service`, `repository`, `dto`, `entity` |
| Google OAuth and two roles                              | `backend/.../security`, `frontend/src/context/AuthContext.jsx`                              |
| Separate Admin and Normal User accounts                 | Seed records and setup instructions above                                                   |
| Allocation, modification, filtering                     | `HostelRoomServiceImpl`, `HostelRoomController`, `RoomsPage.jsx`                            |
| Admin room creation                                     | `CreateRoomModal.jsx`, `hostelApi.js`, `HostelRoomController`, `HostelRoomServiceImpl`      |
| Validation and error handling                           | request DTOs, `GlobalExceptionHandler`, `RestSecurityErrorHandler`                          |
| Conceptual, logical, and implementation database design | `docs/Deliverable2_Database_Design.pdf` and `db/*.sql`                                      |
| Normal and exception demo flows                         | Main user flows above                                                                       |
| Viva feature change map                                 | See the section below                                                                       |
