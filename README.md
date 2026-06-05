# School Admin ERP App (`school_admin_app`)

The **School Admin ERP** application is a premium, feature-rich administration and operations portal designed for school administrators, principals, vice-principals, and office staff to manage school tenancies, registers, and logistics.

## Key Features

- **Full-Screen Authentication**: Immersive full-screen login and registration views styled with brand badges, responsive sizing, and fluid light/dark mode gradients.
- **Visual Analytics Dashboard**: A custom-painted **Weekly Student Attendance Line Chart** (built via CustomPainter with smooth glowing node highlights) and a gradient **Tuition Fee Collection rate progress bar**.
- **Comprehensive User Directory**: Centralized user database that is fully searchable and filterable by roles (Principal, Vice Principal, Office Staff, Teacher, Gatekeeper, Parent).
- **Staff Management & Terminations**: Action panels to register new accounts or mark staff terminations (which updates status and logs termination timestamps securely).
- **Predefined Grade Dropdowns**: Clean enrollment inputs referencing structured lists of classes (`LKG`, `UKG`, and `1` to `12`) and sections (`A` to `Z`).
- **Academics Scheduler**: Planners to assign period timetables and schedule upcoming term examinations.
- **Operations Control**: Real-time panels to review, approve, or reject staff and parent Leave Requests, log fee transactions into the school ledger, and broadcast urgent or general school circular notices.
- **Navigation Drawer**: Responsive sidebar highlighting the active route and displaying tenant workspace metadata (active tenant ID and academic year).

---

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev) (v3+)
- **Architecture & State Management**: [GetX](https://pub.dev/packages/get)
- **Database & Services**: Google [Cloud Firestore](https://pub.dev/packages/cloud_firestore), [Firebase Authentication](https://pub.dev/packages/firebase_auth) (using local secondary apps to handle isolated client registrations without dropping administrative sessions).
- **Responsive Layouts**: [Responsive Framework](https://pub.dev/packages/responsive_framework) to support mobile, tablet, and desktop viewports.
- **Shared Package**: Dependency on [`school_core`](https://github.com/kratosvijay/myschoolapp_core.git) for shared entities and logic wrappers.

---

## Setup & Running Locally

### Prerequisites
1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install).
2. Configure a connected physical device, emulator, or simulator.

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/kratosvijay/myschoolapp_admin_app.git
   cd myschoolapp_admin_app
   ```
2. Retrieve packages (this resolves and downloads the `school_core` library from GitHub):
   ```bash
   flutter pub get
   ```
3. Run the application in development mode:
   ```bash
   flutter run
   ```
