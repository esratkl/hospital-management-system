# Hospital Management System

A comprehensive full-stack hospital management system built with Rails 8 (API-only backend) and React + Vite (frontend). Features JWT authentication, role-based access control, and complete appointment management functionality.

## 🏗️ Architecture

### Backend (Rails 8 API)
- **Framework:** Ruby on Rails 8 (API-only mode)
- **Database:** PostgreSQL 16
- **Authentication:** Custom JWT implementation with BCrypt
- **API Design:** RESTful JSON API
- **Testing:** RSpec (unit/integration), Cucumber (BDD)

### Frontend (React + Vite)
- **Framework:** React 18
- **Build Tool:** Vite
- **Routing:** React Router DOM
- **HTTP Client:** Axios
- **State Management:** Context API
- **Testing:** Cypress (E2E)

---

## 📊 Database Schema

### Users Table
```sql
- id (primary key)
- name (string)
- email (string, unique)
- password_digest (string)
- role (integer: 0=patient, 1=doctor, 2=admin)
- created_at, updated_at
```

### Doctors Table
```sql
- id (primary key)
- user_id (foreign key → users)
- branch (string)
- available_times (jsonb)
- created_at, updated_at
```

### Patients Table
```sql
- id (primary key)
- user_id (foreign key → users)
- birthdate (date)
- phone (string)
- created_at, updated_at
```

### Appointments Table
```sql
- id (primary key)
- doctor_id (foreign key → doctors)
- patient_id (foreign key → patients)
- start_time (datetime)
- end_time (datetime)
- status (integer: 0=pending, 1=confirmed, 2=cancelled, 3=completed)
- created_at, updated_at
```

---

## 🔐 Authentication & Authorization

### JWT Authentication
- Custom JWT implementation using `jwt` gem
- Token expiration: 24 hours
- Token stored in localStorage (frontend)
- Automatic token injection via Axios interceptors

### Roles
1. **Patient** - Book appointments, view own appointments
2. **Doctor** - View own appointments, see patient details
3. **Admin** - Manage users, view all appointments, access reports

### Protected Routes
- Frontend: React Router guards based on user role
- Backend: `authorize_admin!` concern for admin-only endpoints

---

## 🌐 API Endpoints

### Authentication
```
POST   /register              # Create new user account
POST   /login                 # Authenticate and get JWT token
GET    /profile               # Get current user profile
```

### Doctors
```
GET    /doctors               # List all doctors
GET    /doctors/:id/available # Get doctor's available time slots
```

### Appointments
```
POST   /appointments          # Create new appointment (patient only)
GET    /appointments          # List appointments (role-based filtering)
```

### Admin (Admin Only)
```
GET    /admin/users           # List all users
GET    /admin/appointments    # List all appointments (with filters)
GET    /admin/reports         # Get statistics and reports
```

---

## 🧪 Testing Strategy

### Backend Testing

#### RSpec (TDD)
- **Model Tests:** Validations, associations, business logic
- **Request Tests:** API endpoints, authentication, authorization
- **Coverage:** 36/37 model tests passing (97.3%)

```bash
# Run all tests
bundle exec rspec

# Run specific tests
bundle exec rspec spec/models
bundle exec rspec spec/requests
```

#### Cucumber (BDD)
- **Feature Files:** Gherkin scenarios in Turkish
- **Scenarios:**
  - Patient appointment booking flow
  - Doctor appointment viewing flow
  - Admin statistics viewing flow

```bash
# Run all scenarios
bundle exec cucumber

# Run specific feature
bundle exec cucumber features/patient_appointment_booking.feature
```

### Frontend Testing

#### Cypress (E2E)
- **Patient Flow:** Login → Select doctor → Book appointment
- **Doctor Flow:** Login → View appointments
- **Admin Flow:** Login → View users → View reports
- **Video Recording:** Automatic in headless mode

```bash
# Open Cypress UI
npm run cypress:open

# Run headless with video
npm run cypress:run
```

---

## 🗄️ PostgreSQL Configuration

### Database Setup
```yaml
# config/database.yml
default: &default
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
  username: postgres
  password: 1234
  host: localhost
  port: 5432

development:
  <<: *default
  database: hospital_management_system_development

test:
  <<: *default
  database: hospital_management_system_test

production:
  <<: *default
  database: hospital_management_system_production
```

### Database Commands
```bash
# Create databases
rails db:create

# Run migrations
rails db:migrate

# Seed data
rails db:seed

# Reset database
rails db:reset
```

---

## 🚀 Getting Started

### Prerequisites
- Ruby 3.x
- Rails 8.x
- PostgreSQL 16
- Node.js 18+
- npm or yarn

### Backend Setup
```bash
cd backend

# Install dependencies
bundle install

# Setup database
rails db:create
rails db:migrate
rails db:seed

# Start server
rails server -p 3000
```

**Backend runs on:** `http://localhost:3000`

### Frontend Setup
```bash
cd frontend

# Install dependencies
npm install

# Start development server
npm run dev
```

**Frontend runs on:** `http://localhost:5173`

---

## 👥 Demo Accounts

### Patient
- **Email:** ayse@example.com
- **Password:** password123

### Doctor
- **Email:** ahmet@example.com
- **Password:** password123

### Admin
- **Email:** admin@example.com
- **Password:** password123

---

## 📁 Project Structure

```
hospital_management_system/
├── backend/                    # Rails API
│   ├── app/
│   │   ├── controllers/
│   │   │   ├── api/
│   │   │   │   ├── auth_controller.rb
│   │   │   │   └── v1/
│   │   │   │       ├── doctors_controller.rb
│   │   │   │       ├── appointments_controller.rb
│   │   │   │       └── admin/
│   │   │   └── concerns/
│   │   │       └── authenticable.rb
│   │   ├── models/
│   │   │   ├── user.rb
│   │   │   ├── doctor.rb
│   │   │   ├── patient.rb
│   │   │   └── appointment.rb
│   │   └── lib/
│   │       └── json_web_token.rb
│   ├── spec/                   # RSpec tests
│   │   ├── models/
│   │   ├── requests/
│   │   └── factories/
│   ├── features/               # Cucumber BDD
│   │   ├── patient_appointment_booking.feature
│   │   ├── doctor_appointment_viewing.feature
│   │   └── admin_statistics_viewing.feature
│   └── config/
│       ├── database.yml
│       └── routes.rb
│
└── frontend/                   # React + Vite
    ├── src/
    │   ├── components/
    │   │   ├── Login.jsx
    │   │   ├── PatientDashboard.jsx
    │   │   ├── DoctorDashboard.jsx
    │   │   └── AdminDashboard.jsx
    │   ├── context/
    │   │   └── AuthContext.jsx
    │   ├── services/
    │   │   └── api.js
    │   └── App.jsx
    ├── cypress/                # E2E tests
    │   ├── e2e/
    │   │   ├── patient-flow.cy.js
    │   │   ├── doctor-flow.cy.js
    │   │   └── admin-flow.cy.js
    │   └── support/
    └── cypress.config.js
```

---

## 🔧 Key Features

### Patient Features
✅ View all available doctors  
✅ Check doctor availability  
✅ Book appointments (future dates only)  
✅ View own appointments  
✅ Appointment status tracking  

### Doctor Features
✅ View all appointments  
✅ See patient details  
✅ Statistics dashboard  
✅ Appointment filtering  

### Admin Features
✅ User management (list all users)  
✅ Appointment management (view all)  
✅ Comprehensive reports:
  - Total appointment count
  - Doctor statistics
  - Daily appointment graph (30 days)
  - Status breakdown

---

## 🛡️ Security Features

- BCrypt password hashing
- JWT token-based authentication
- Role-based access control (RBAC)
- Protected API endpoints
- CORS configuration
- SQL injection prevention (ActiveRecord)
- XSS protection

---

## 📦 Dependencies

### Backend
- `rails` - Web framework
- `pg` - PostgreSQL adapter
- `bcrypt` - Password hashing
- `jwt` - JSON Web Tokens
- `rspec-rails` - Testing framework
- `factory_bot_rails` - Test data generation
- `cucumber-rails` - BDD testing
- `shoulda-matchers` - RSpec matchers

### Frontend
- `react` - UI library
- `react-router-dom` - Routing
- `axios` - HTTP client
- `vite` - Build tool
- `cypress` - E2E testing

---

## 📝 Development Workflow

1. **Backend Development**
   - Write failing test (TDD)
   - Implement feature
   - Run tests
   - Refactor

2. **Frontend Development**
   - Create component
   - Connect to API
   - Style with CSS
   - Test with Cypress

3. **Integration**
   - Test full user flow
   - Run E2E tests
   - Verify video recordings

---

## 🐛 Troubleshooting

### Database Connection Issues
```bash
# Check PostgreSQL is running
pg_isready

# Restart PostgreSQL
# Windows: Services → PostgreSQL
# Mac: brew services restart postgresql
```

### Port Already in Use
```bash
# Backend (port 3000)
lsof -ti:3000 | xargs kill -9

# Frontend (port 5173)
lsof -ti:5173 | xargs kill -9
```

### CORS Issues
Ensure `config/initializers/cors.rb` allows `localhost:5173`

---

## 📄 License

This project is created for educational purposes.

---

## 👨‍💻 Author

Hospital Management System - Full Stack Application

**Tech Stack:** Rails 8 + React 18 + PostgreSQL + JWT + RSpec + Cucumber + Cypress
