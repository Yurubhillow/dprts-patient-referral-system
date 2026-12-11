<div align="center">

# 🏥 DPRTS
### Digital Patient Referral and Transfer System

**Refer patients faster. Track every transfer. Close the loop with feedback.**

A secure web system that lets health facilities send, receive and follow up patient referrals, from the dispensary to the national referral hospital.

![PHP](https://img.shields.io/badge/PHP-7.4%2B-777BB4?style=for-the-badge&logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-MariaDB-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-Vanilla-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white)
![XAMPP](https://img.shields.io/badge/XAMPP-FB7A24?style=for-the-badge&logo=xampp&logoColor=white)

</div>

---

## 📖 Table of Contents

- [About the project](#-about-the-project)
- [Key features](#-key-features)
- [User roles](#-user-roles)
- [How a referral works](#-how-a-referral-works)
- [Tech stack](#-tech-stack)
- [Getting started](#-getting-started)
- [Demo accounts](#-demo-accounts)
- [Project structure](#-project-structure)
- [Database design](#-database-design)
- [Security](#-security)
- [Known limitations](#-known-limitations)
- [Roadmap](#-roadmap)
- [Author](#-author)

---

## 🎯 About the project

In many health facilities, a patient who needs a service the facility does not offer is referred with a paper note or a phone call. The receiving hospital is often not warned, nobody can see where the patient is, and the sending facility never learns the outcome.

**DPRTS** replaces that with one system where every referral has **one record, one status and one history**:

- The sending facility creates the referral electronically.
- The receiving facility is notified immediately and accepts it or rejects it with a reason.
- Both sides follow the patient through **Pending → Accepted → In Transit → Received**.
- The receiving facility sends the **outcome back** to the sender.
- Administrators manage users and facilities, review an audit trail, and produce reports.

This project was developed as a final year project for the Bachelor of Information Technology at Mount Kenya University, School of Computing and Informatics.

---

## ✨ Key features

| | Feature | What it gives you |
| --- | --- | --- |
| 📝 | **Electronic referrals** | Structured form with diagnosis, clinical summary, treatment given, reason, urgency and transport mode |
| 🔔 | **Instant notifications** | The other facility is alerted at every step; unread counts show in the sidebar and bell |
| 🚑 | **Live status tracking** | Progress bar and full timeline showing who did what, when, and with which comment |
| ✅ | **Accept or reject** | Rejections must include a reason; a rejected referral can be re-sent to another facility |
| 💬 | **Outcome feedback** | Admitted, Treated and discharged, Referred further, or Died, with notes and follow-up instructions |
| 🧑‍⚕️ | **Patient registry** | Registration with Kenyan phone and ID validation, duplicate ID check, and referral history per patient |
| 📊 | **Dashboards and reports** | Per-role dashboards, filters by date, status and facility, weekly, monthly or yearly grouping, printing, and CSV export for Excel |
| 🛡️ | **Role-based access** | Three roles, with data limited by facility |
| 🕵️ | **Audit log** | Every important action recorded with user, time and IP address |
| 📱 | **Responsive design** | Works on desktop, tablet and phone, with a clean print layout |

---

## 👥 User roles

Each user belongs to one facility and holds one role. The **role** decides what actions exist; the **facility** decides which records are visible.

| Capability | 🛠️ Administrator | 🩺 Health worker (referring) | 🏥 Receiving staff |
| --- | :---: | :---: | :---: |
| See referrals | All facilities | Outgoing from own facility | Incoming to own facility |
| Register patients | ❌ (view only) | ✅ | ❌ |
| Create a referral | ❌ | ✅ | ❌ |
| Accept or reject | ❌ | ❌ | ✅ |
| Mark In Transit | ❌ | ✅ | ❌ |
| Confirm arrival (Received) | ❌ | ❌ | ✅ |
| Send feedback | ❌ | ❌ | ✅ |
| Reports and CSV export | All | Own outgoing | Own incoming |
| Manage users and facilities | ✅ | ❌ | ❌ |
| View audit log | ✅ | ❌ | ❌ |

> The administrator is deliberately read-only on referrals. This is separation of duties: whoever manages accounts cannot alter a clinical record.

---

## 🔄 How a referral works

```mermaid
stateDiagram-v2
    state "In Transit" as InTransit
    [*] --> Pending: Health worker creates referral
    Pending --> Accepted: Receiving staff accepts
    Pending --> Rejected: Receiving staff rejects (reason required)
    Accepted --> InTransit: Health worker marks In Transit
    Accepted --> Received: Receiving staff confirms arrival
    InTransit --> Received: Receiving staff confirms arrival
    Received --> [*]
    Rejected --> [*]
```

1. **Register** the patient (health worker).
2. **Create** the referral. It is saved as *Pending* and the receiving facility is notified.
3. **Respond**. The receiving staff accept, or reject with a reason.
4. **Transfer**. The sender marks the patient *In Transit* and records the transfer details.
5. **Arrive**. The receiving staff confirm the patient was *Received*.
6. **Feedback**. The receiving facility sends the outcome and follow-up instructions back.

Every status change updates the referral, adds a history entry, notifies the other facility and writes an audit record. The server enforces the allowed steps, so a forged request for a step that is not allowed is refused.

---

## 🧰 Tech stack

| Layer | Technology |
| --- | --- |
| Front end | HTML5, CSS3, vanilla JavaScript, inline SVG icons (no libraries) |
| Back end | PHP (procedural, `mysqli` with prepared statements) |
| Database | MySQL / MariaDB (InnoDB, foreign keys) |
| Server | Apache via XAMPP |
| Architecture | Client-server, one PHP file per screen with shared helpers |
| Methodology | Waterfall |

---

## 🚀 Getting started

### Prerequisites

- [XAMPP](https://www.apachefriends.org/) (Apache, MySQL and phpMyAdmin), or any stack with PHP 7.4 or later and MySQL or MariaDB

### Installation

1. **Clone the repository** into your web server folder:

   ```bash
   cd C:/xampp/htdocs        # Windows
   # cd /opt/lampp/htdocs    # Linux
   git clone <your-repository-url> dprts
   ```

2. **Start** Apache and MySQL from the XAMPP Control Panel.

3. **Import the database.** Open [http://localhost/phpmyadmin](http://localhost/phpmyadmin), choose **Import**, select `database/drts_db.sql`, and click **Go**.

   > ⚠️ The script runs `DROP DATABASE IF EXISTS drts_db` first. Do not import it over a database you want to keep.

4. **Check the connection settings** in `config/db.php`. The defaults match a fresh XAMPP install:

   | Setting | Default | Environment variable |
   | --- | --- | --- |
   | Host | `localhost` | `DB_HOST` |
   | User | `root` | `DB_USER` |
   | Password | *(empty)* | `DB_PASS` |
   | Database | `drts_db` | `DB_NAME` |

5. **Open the system:** [http://localhost/dprts/](http://localhost/dprts/)

---

## 🔑 Demo accounts

The SQL file loads sample data (7 facilities, 7 users, 9 patients and 11 referrals) so every status can be demonstrated. The patients are fictional.

| Username | Password | Role | Facility |
| --- | --- | --- | --- |
| `admin` | `Admin@123` | Administrator | Garissa County Referral Hospital |
| `fatuma` | `Pass@123` | Health worker | Dadaab Sub-County Hospital |
| `otieno` | `Pass@123` | Health worker | Masalani Sub-County Hospital |
| `mercy` | `Pass@123` | Receiving staff | Garissa County Referral Hospital |
| `abdi` | `Pass@123` | Receiving staff | Kenyatta National Hospital |

> 🔒 These accounts are for testing only. Change or delete them, and remove the demo box from `login.php`, before any real use.

### Try the full flow in two minutes

1. Log in as **fatuma** and send a referral to *Garissa County Referral Hospital*.
2. In a second browser window, log in as **mercy** and **Accept** it.
3. As **fatuma**, press **Mark as In Transit**.
4. As **mercy**, press **Mark as Received**, then **Send feedback**.
5. Log in as **admin** and open **Reports** and **Audit Log** to see everything that happened.

---

## 📁 Project structure

```
.
├── index.php              Entry point: redirects to login or dashboard
├── login.php              Authentication
├── logout.php             Ends the session
├── dashboard.php          Role-based summary and charts
├── patients.php           Register and search patients
├── patient_view.php       Patient record and referral history
├── referral_create.php    Referral form
├── referrals.php          Outgoing, incoming and all referral lists
├── referral_view.php      Referral details, actions, timeline and feedback
├── notifications.php      Facility alerts
├── reports.php            Filtered reports, print and CSV export
├── users.php              User management (admin)
├── facilities.php         Facility management (admin)
├── audit_log.php          Audit trail (admin)
├── profile.php            Own profile and password change
├── config/
│   └── db.php             Database connection and settings
├── includes/
│   ├── functions.php      Shared helpers: database, security, access rules
│   ├── header.php         Layout, sidebar and top bar
│   └── footer.php         Layout end and script loading
├── assets/
│   ├── css/style.css      Styling and print rules
│   └── js/app.js          Browser-side validation and helpers
└── database/
    └── drts_db.sql        Tables and sample data
```

---

## 🗄️ Database design

Eight InnoDB tables with foreign keys. A referral links one patient, one sending facility, one receiving facility and one referring user.

```mermaid
erDiagram
    FACILITIES ||--o{ USERS : "employs"
    FACILITIES ||--o{ PATIENTS : "registers"
    USERS ||--o{ PATIENTS : "registered by"
    PATIENTS ||--o{ REFERRALS : "is referred in"
    FACILITIES ||--o{ REFERRALS : "sends and receives"
    USERS ||--o{ REFERRALS : "creates"
    REFERRALS ||--o{ REFERRAL_TRACKING : "has history"
    REFERRALS ||--o| FEEDBACK : "receives"
    FACILITIES ||--o{ NOTIFICATIONS : "is alerted by"
    USERS ||--o{ AUDIT_LOGS : "performs"
```

| Table | Purpose |
| --- | --- |
| `facilities` | Hospitals and health centres with KEPH level 2 to 6 |
| `users` | Staff accounts with role and status |
| `patients` | Demographics, next of kin, registering facility |
| `referrals` | The referral and its current status |
| `referral_tracking` | One row per status change (the history) |
| `feedback` | Outcome sent back, one per referral |
| `notifications` | Alerts addressed to a facility |
| `audit_logs` | User, action, details and IP address |

**Design choices:** the current status is kept on the referral for fast filtering, while the full history lives in `referral_tracking`. ENUM columns let the database reject invalid values. Core records use `ON DELETE RESTRICT` so history can never be orphaned, which is why users are deactivated rather than deleted. Alerts go to a facility rather than a person, because staff work in shifts.

---

## 🔐 Security

| Threat | Protection |
| --- | --- |
| SQL injection | Prepared statements with bound parameters for every query |
| Cross-site scripting | All output escaped with `htmlspecialchars` |
| Cross-site request forgery | Per-session token on every form, verified with `hash_equals()` |
| Password theft | Passwords hashed with bcrypt via `password_hash()` and never stored in the session |
| Session hijacking | HttpOnly and SameSite cookies, new session ID at login, 30-minute inactivity timeout |
| Password guessing | Login blocked for 2 minutes after 5 failed attempts |
| Unauthorised access | Role checks, facility-level data scoping, and status rules on every action |
| Lack of accountability | Audit log of important actions with user, time and IP |
| Bad input | Validation in the browser and again on the server (Kenyan phone format, ID length, dates, allowed values) |
| Data integrity | Foreign keys, ENUM columns, and a transaction when a referral is created |

---

## ⚠️ Known limitations

This is a working prototype for a local XAMPP setup, not yet a hospital-ready product.

- The login lockout is tied to the session rather than to the account or IP address.
- A user's role and status are copied into the session at login, so changes apply at the next login.
- No HTTPS enforcement; use TLS and the `Secure` cookie flag in production.
- Demo credentials are shown on the login page and in the SQL file.
- Lists are not paginated, and the audit log shows the last 300 entries.
- Notifications are in-app only, with no SMS or email, and there are no file attachments.
- CSV export does not neutralise cells that begin with `=`.

---

## 🗺️ Roadmap

- [ ] SMS alerts to the sending and receiving facilities
- [ ] Attachments for lab and imaging results
- [ ] Progressive web app with offline support for poor connectivity
- [ ] Two-factor login and a facility-level administrator role
- [ ] Response-time reports and escalation for unanswered emergency referrals
- [ ] Integration with national health information systems and hospital records
- [ ] Review against the Kenya Data Protection Act, 2019: consent, retention and encryption at rest

---

## 👤 Author

**Yurub Abdullahi Hillow**
Bachelor of Information Technology, Mount Kenya University, School of Computing and Informatics

---

<div align="center">

*Built to make every referral visible, accountable and complete.*

</div>
