# Vehicle Service Booking System

An MCA academic project: a complete web application where customers book vehicle servicing online and
an administrator manages the workshop.
Built **only** with HTML5, CSS3, vanilla JavaScript, Core Java, Servlets, JSP, JDBC and MySQL on Apache Tomcat.
No Spring Boot, React, Angular, Python, PHP or Node.js is used.

---

## 1. Project objectives

* Let customers register, add their vehicles, choose a service, pick a date and time slot, and book online.
* Let customers follow a booking through its life cycle: **Pending → Confirmed → In Progress → Completed** (or **Cancelled**).
* Give the administrator tools to manage customers, vehicles, services, prices, time slots and bookings.
* Demonstrate **Data Structures in real, working Java code** (ArrayList, LinkedList, HashMap, Queue and Sorting).
* Demonstrate clean layered design: Model, DAO (JDBC), Servlet (controller) and JSP (view).

## 2. Features and modules

### Customer
| Module | What it does |
|---|---|
| Registration / login / logout | Registers a customer, stores the details in MySQL, password hashed with PBKDF2 + salt |
| Profile | Update name, phone, address; change password |
| Dashboard | Welcome message, total / pending / completed counts, recent bookings, quick booking box |
| Vehicles | Add, view, update, delete vehicles (Car / Bike / Scooter, registration number, brand, model, year) |
| Services | 8 services with description and estimated price; sort by price; find a service by ID |
| Online booking | Choose vehicle, service, date, time slot, comments; live estimated cost; live free-slot count; confirmation page |
| My bookings | List with filter and date sort; booking details with status track; cancel **pending** bookings |
| Service history | Completed services, date and cost, filter by vehicle, total spent |
| Feedback | 1-5 star rating and comment for completed services; view earlier feedback |

### Administrator (separate login at `/admin-login`)
| Module | What it does |
|---|---|
| Dashboard | Customers, vehicles, services, bookings per status, revenue, average rating |
| Customers / Vehicles | View all registered customers and vehicles (with live search) |
| Services | Add service types, update details and prices, delete (or mark unavailable if already booked) |
| Bookings | View all, filter, sort by date, **Confirm / Reject**, update status step by step, set final cost |
| Pending queue | FIFO queue of pending requests with a "Confirm next in queue" button |
| Slots and dates | Add / edit / delete time slots, set bookings-per-slot limit, close specific dates |
| Feedback | All customer feedback and the average rating |
| Records | All completed service records and total revenue |
| Data structures | A page that shows every data structure working on live database data (handy for the viva) |

## 3. Technologies used

| Layer | Technology |
|---|---|
| Frontend | HTML5, CSS3 (responsive, no framework), vanilla JavaScript |
| Backend | Core Java 11+ |
| Web layer | Java Servlets 4.0 and JSP 2.3 with JSTL 1.2 |
| Database access | JDBC with `PreparedStatement` |
| Database | MySQL 8 |
| Server | Apache Tomcat **9.0.x** |
| Build | Maven (WAR project) |
| IDE | Eclipse IDE for Enterprise Java and Web Developers, or VS Code |

## 4. Software requirements

| Software | Version | Notes |
|---|---|---|
| JDK | 11 or newer (17 recommended) | Set `JAVA_HOME` |
| Apache Tomcat | **9.0.x** | **Do not use Tomcat 10 or 11**: they use `jakarta.*` packages, this project uses `javax.*` |
| MySQL Server | 8.0 (5.7 also works) | plus MySQL Workbench or the `mysql` command line |
| Maven | 3.6+ | Eclipse and VS Code Java extensions include Maven support |
| Eclipse | "IDE for Enterprise Java and Web Developers" (2022-03 or newer) | Needs the Web Tools (WTP) plug-ins |
| VS Code (optional) | latest | Extension Pack for Java, Community Server Connectors (or Tomcat for Java) |

## 5. Project structure

```
Vehicle_Service_Booking_System/
├── pom.xml                      Maven build file (WAR)
├── database.sql                 MySQL script: database, tables, sample data
├── README.md
├── docs/screenshots/            Application screenshots
└── src/main/
    ├── java/
    │   ├── model/               User, Admin, Vehicle, Service, TimeSlot, BlockedDate, Booking, Feedback
    │   ├── dao/                 UserDAO, AdminDAO, VehicleDAO, ServiceDAO, TimeSlotDAO, BookingDAO, FeedbackDAO
    │   ├── servlet/             BaseServlet + one servlet per page group (customer and admin)
    │   ├── filter/              EncodingFilter (UTF-8), AuthFilter (login, roles, CSRF token)
    │   ├── util/                DBConnection, PasswordUtil, ValidationUtil, Flash
    │   └── datastructures/      ServiceCatalog, VehicleList, ServiceHistoryList, BookingQueue, SortUtil, DataStructuresDemo
    ├── resources/db.properties  JDBC settings (edit your MySQL password here)
    └── webapp/
        ├── index.jsp, 404.html
        ├── css/style.css   js/app.js   images/
        └── WEB-INF/
            ├── web.xml
            └── views/          All JSP pages (common/, customer/, admin/)
```

JSP pages live under `WEB-INF/views`, so they cannot be opened directly by typing their address: every page is
reached through a servlet that first loads the data from MySQL.

## 6. Database setup

1. Start MySQL.
2. Run the script (it drops and re-creates the database `vehicle_service_booking`):

   **Command line**
   ```
   mysql -u root -p < database.sql
   ```
   **MySQL Workbench**: File → Open SQL Script → choose `database.sql` → click the lightning-bolt button.

3. Check: `USE vehicle_service_booking; SHOW TABLES;` shows `users, admin, vehicles, services, time_slots, blocked_dates, bookings, feedback`.

Tables: the six required tables (`users`, `admin`, `vehicles`, `services`, `bookings`, `feedback`) plus two small
helper tables, `time_slots` and `blocked_dates`, which the "manage appointment dates and time slots" admin
feature needs.

```
users 1───* vehicles 1───* bookings *───1 services
  │                          │   *───1 time_slots
  └──────────────────────────┘   1───0..1 feedback          blocked_dates (closed days)
```
All relations use foreign keys; sample data contains 3 customers, 5 vehicles, 8 services, 4 time slots and
bookings in every status.

## 7. JDBC configuration

Open `src/main/resources/db.properties` and change the user and password to match **your** MySQL server:

```
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/vehicle_service_booking?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata&useUnicode=true&characterEncoding=UTF-8
db.username=root
db.password=root
```
`util.DBConnection` reads this file. To test the connection alone, run `util.DBConnection` as a Java Application
(it prints "MySQL connection OK").

## 8. Tomcat setup

1. Download **Apache Tomcat 9.0.x** (zip) from <https://tomcat.apache.org/download-90.cgi> and extract it, for example to `C:\apache-tomcat-9.0.xx`.
2. You do not need to edit any Tomcat file; the IDE deploys the project for you.

## 9. Import and run: Eclipse

1. Extract `Vehicle_Service_Booking_System.zip`.
2. **File → Import → Maven → Existing Maven Projects** → select the extracted folder → Finish.
   Wait until the bottom-right progress bar finishes (Maven downloads the MySQL driver and JSTL).
3. Add the server: **Window → Preferences → Server → Runtime Environments → Add → Apache Tomcat v9.0** → choose your Tomcat folder and your JDK.
4. Right-click the project → **Run As → Run on Server** → choose Tomcat 9 → Finish.
5. Open the URL Eclipse shows, normally `http://localhost:8080/VehicleServiceBooking/`.
   (If the address differs, set **Project → Properties → Web Project Settings → Context root** to `VehicleServiceBooking`.)

Problems? Right-click project → **Maven → Update Project** (tick *Force Update*), then **Project → Clean**.

## 10. Import and run: VS Code

1. Install the extensions **Extension Pack for Java** and **Community Server Connectors** (or *Tomcat for Java*).
2. **File → Open Folder** → the extracted project folder. Let Java and Maven finish loading.
3. Build the WAR: open a terminal in the project folder and run
   ```
   mvn clean package
   ```
   This creates `target/VehicleServiceBooking.war`.
4. In the **Servers** view add your Tomcat 9 folder, right-click the server → **Add Deployment** → choose the WAR → **Start Server**.
   (Without extensions you can simply copy the WAR to `<tomcat>/webapps/` and run `bin/startup.bat`.)
5. Open `http://localhost:8080/VehicleServiceBooking/`.

## 11. Sample logins

| Role | Login | Password |
|---|---|---|
| Customer | `rahul@example.com` | `Customer@123` |
| Customer | `priya@example.com` | `Customer@123` |
| Customer | `arjun@example.com` | `Customer@123` |
| **Admin** (at `/admin-login`) | `admin` | `Admin@123` |

You can also create a new customer on the **Create account** page.

## 12. How to test the project (checklist)

Follow this order; each step names the page to use.

1. **Registration**: Create account → try a weak password (error shown) → register properly → you are sent to Log in.
2. **Login / logout**: log in, check the dashboard, click Log out, press the browser Back button (login is required again).
3. **Vehicle registration**: My vehicles → add `KA01XY4321`, Car, Maruti, Swift → edit it → delete it (a vehicle with bookings cannot be deleted).
4. **Service listing**: Services → sort by price → search by service ID.
5. **Booking**: Book a service → choose vehicle, service (cost appears), a date, a slot → Submit → confirmation page with queue position.
6. **Cancel**: My bookings → Cancel the pending booking. Confirmed or later bookings have no Cancel button.
7. **Admin login**: `/admin-login` → admin / Admin@123.
8. **Status updates**: Bookings → *Confirm next in queue* (FIFO) → Manage a booking → Confirmed → In Progress → Completed (enter a final cost).
9. **History and feedback**: log in as the customer → Service history shows the completed job → Feedback → give 5 stars.
10. **Admin management**: add / edit / delete a service, close a date under Slots, view Feedback and Records.
11. **Data structures**: Admin → *Data structures* page.

## 13. Data Structures: where each one is implemented

All classes are in `src/main/java/datastructures/` and are used by real servlets, not just described here.

| Structure | Class | What it does | Used in |
|---|---|---|---|
| **ArrayList** | `VehicleList` | Stores and displays vehicles; find, filter by type, remove | `VehicleServlet`, `CustomerBookingServlet` (vehicle drop-down) |
| **LinkedList** | `ServiceHistoryList` | Service history; `addFirst()` keeps the newest service at the head; per-vehicle sub-list; total spent | `HistoryServlet` |
| **HashMap** | `ServiceCatalog` | `HashMap<Integer, Service>`: gets a service name and **price by service ID** in O(1) | `CustomerBookingServlet` (price of the booking), `ServiceListServlet` (find by ID) |
| **Queue** | `BookingQueue` | FIFO queue of pending bookings: `enqueue`, `dequeue`, `peek`, `positionOf` | `AdminBookingServlet` ("Confirm next in queue"), booking details ("queue position") |
| **Sorting** | `SortUtil` | **Insertion sort** for services by price; **merge sort** for bookings by date (written by hand) | `ServiceListServlet`, `AdminServiceServlet`, booking lists |

Run the console demo (no database or server needed): right-click `datastructures/DataStructuresDemo.java` → Run As → Java Application.

### Viva quick answers
* **Why HashMap for services?** Looking up a price by ID is O(1) on average, instead of scanning a list.
* **Why a Queue for pending bookings?** Requests must be served first-come, first-served (FIFO). `poll()` removes the head.
* **Why LinkedList for history?** Adding a new record at the front with `addFirst()` is O(1) and needs no shifting of elements.
* **Why ArrayList for vehicles?** Indexed access and simple iteration for display; the list is small and read often.
* **Complexity:** insertion sort O(n²) (fine for ~10 services); merge sort O(n log n) and stable (used for bookings, which grow).
* **Is the queue stored in memory between requests?** The pending bookings live in MySQL (the permanent record). On each request the queue is rebuilt in arrival order, so the Queue always matches the database and nothing is lost when Tomcat restarts.

## 14. Security and validation

* Passwords: **PBKDF2WithHmacSHA256**, 65,536 iterations, random 16-byte salt per user (`util.PasswordUtil`). Plain passwords are never stored or logged.
* **SQL injection**: every query uses `PreparedStatement`.
* **XSS**: all output uses `<c:out>`, which HTML-escapes text.
* **Role-based access**: `AuthFilter` protects `/customer/*` (customers only) and `/admin/*` (admin only).
* **CSRF**: every POST must carry the session's secret `_csrf` token, otherwise the server answers 403.
* **Session fixation**: the old session is destroyed and a new one created at login. Session cookie is `HttpOnly`; timeout 30 minutes.
* **Ownership checks**: a customer can only see, change or cancel his own vehicles and bookings.
* **Server-side validation** for every form (the JavaScript checks are only for convenience).
* **Booking rules**: date from tomorrow up to 90 days ahead, not a closed date, slot must have free capacity, only pending bookings can be cancelled, and the admin can only follow the allowed status path (Pending → Confirmed → In Progress → Completed; Pending/Confirmed → Cancelled).

## 15. Troubleshooting

| Problem | Fix |
|---|---|
| `HTTP 404` on the home address | The context path is different. Use the URL Eclipse shows or set the context root to `VehicleServiceBooking` |
| `ClassNotFoundException: javax.servlet...` or JSP errors on startup | You are using Tomcat 10/11. Use **Tomcat 9** |
| "Something went wrong... check that MySQL is running" | MySQL is not running, or `db.properties` has the wrong password, or `database.sql` was not run |
| `Access denied for user 'root'` | Edit `db.username` / `db.password` in `src/main/resources/db.properties` and restart Tomcat |
| `Unable to load authentication plugin` / public key error | Already handled by `allowPublicKeyRetrieval=true` in the URL |
| `The absolute uri http://java.sun.com/jsp/jstl/core cannot be resolved` | Maven did not download JSTL: *Maven → Update Project (force update)* |
| Rupee sign or icons look garbled | Re-run `database.sql` (it starts with `SET NAMES utf8mb4`) |
| Port 8080 in use | Change the Tomcat HTTP port (Eclipse: double-click the server → Ports) |

## 16. Application screenshots

See `docs/screenshots/` (home, validation, customer dashboard, vehicles, services, booking form, confirmation,
bookings, history, feedback, mobile views, admin dashboard, bookings and queue, manage booking, services,
slots and data structures page).
