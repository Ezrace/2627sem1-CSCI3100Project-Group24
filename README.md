# CUHK Lost and Found System

**CSCI3100 Software Engineering — Group 24**
[![CI](https://github.com/Ezrace/2627sem1-CSCI3100Project-Group24/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Ezrace/2627sem1-CSCI3100Project-Group24/actions/workflows/ci.yml)
A web-based lost and found management system developed using Ruby on Rails to streamline the reporting, searching, claiming and collection of lost property across university facilities.

> **Disclaimer:** This application is developed for the CSCI3100 Software Engineering course. It is a demonstration system and is not an official service of The Chinese University of Hong Kong. All demonstration accounts and records are fictional.

## 1. Project Overview

Lost property management across university facilities can involve fragmented records, manual communication and inefficient ownership verification.

The CUHK Lost and Found System aims to provide a centralized platform where users can search for found items, submit ownership claims and track their claim status. Facility staff can manage found property and process ownership claims, while administrators oversee system users and facilities.

### Project Objectives

- Provide a centralized platform for managing lost and found property.
- Improve the efficiency of searching for and recovering lost items.
- Establish a structured ownership verification and collection workflow.
- Protect sensitive claimant information through role-based access control.
- Maintain accountability through audit records.
- Apply software engineering practices, including Agile development, version control, automated testing and continuous integration.

## 2. System Features

The following describes the intended system functionality. Refer to the implementation status section for features requiring further verification.

### Claimant

- Browse publicly available found items.
- Search items by keyword, category and facility.
- Register and log in to a personal account.
- Submit ownership claims with supporting evidence.
- Provide contact information for ownership verification.
- View submitted claims and their current status.
- Track the progress of approved or rejected claims.

### Facility Staff

- Access a facility-specific staff dashboard.
- Register newly found items.
- View and manage found item records.
- Update item descriptions and relevant information.
- Review ownership claims.
- Approve or reject claims based on supporting evidence.
- Confirm the collection of approved items.
- Access records associated with their assigned facility.

### Administrator

- Oversee the system across multiple facilities.
- Manage staff accounts and permissions.
- Manage facility information.
- Access system-wide item management functions.
- Review audit records and administrative activities.

## 3. User Roles and Permissions

| Functionality | Guest | Claimant | Staff | Admin |
|---|:---:|:---:|:---:|:---:|
| Browse found items | Yes | Yes | Yes | Yes |
| Search found items | Yes | Yes | Yes | Yes |
| Register claimant account | Yes | — | — | Yes |
| Submit ownership claim | No | Yes | No | No |
| View own claims | No | Yes | No | No |
| Register found items | No | No | Yes | Yes |
| Manage facility items | No | No | Own facility | All facilities |
| Review ownership claims | No | No | Own facility | Authorized access |
| Confirm item collection | No | No | Own facility | Authorized access |
| Create staff accounts | No | No | No | Yes |
| Manage users and facilities | No | No | No | Yes |
| Review system audit logs | No | No | No | Yes |

This table represents the intended authorization policy. Server-side authorization and facility isolation must be verified through testing.

## 4. System Workflow

The main workflow of the application is:

1. Facility staff register a found item.
2. The item becomes available in the public item listing.
3. A claimant searches for the item.
4. The claimant submits an ownership claim with supporting evidence.
5. Facility staff review the submitted claim.
6. Staff approve or reject the claim.
7. If approved, the claimant arranges to collect the item.
8. Staff confirm collection and update the item status.
9. Relevant activities are recorded for accountability.

### Item Status Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Available
    Available --> ClaimPending: Claim submitted
    ClaimPending --> Available: Claim rejected
    ClaimPending --> ClaimPending: Claim approved
    ClaimPending --> Collected: Approved claim collected
    Collected --> [*]
```

### Claim Status Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Pending
    Pending --> Approved
    Pending --> Rejected
    Approved --> [*]
    Rejected --> [*]
```

### Business Rules

- Each found item belongs to a facility.
- Each staff member is assigned to a facility.
- Claims can only be submitted for available items.
- An item must not have multiple active ownership claims.
- Rejected claims allow the corresponding item to become available again.
- Only approved claims are eligible for collection.
- Collected items cannot be claimed again.
- Claimants must not access other users' private claim information.
- Facility staff must not manage records belonging to unauthorized facilities.

## 5. Technology Stack

| Component | Technology |
|---|---|
| Programming language | Ruby |
| Web framework | Ruby on Rails 8.1 |
| Database | SQLite3 |
| Frontend | HTML, CSS, JavaScript and ERB |
| Frontend interaction | Hotwire, Turbo and Stimulus |
| Asset management | Propshaft and Importmap |
| Web server | Puma |
| Password authentication | BCrypt and Rails `has_secure_password` |
| Unit and integration testing | RSpec |
| Behaviour-driven development | Cucumber |
| Browser testing | Capybara and Selenium |
| Test coverage | SimpleCov |
| Code quality | RuboCop |
| Security analysis | Brakeman and Bundler Audit |
| Version control | Git and GitHub |
| Continuous integration | GitHub Actions |
| Development environment | GitHub Codespaces |

## 6. System Architecture

The application follows the Model-View-Controller (MVC) architecture provided by Ruby on Rails.

```mermaid
flowchart TD
    U[User Browser] --> R[Rails Router]
    R --> C[Controllers]
    C --> S[Business Logic and Services]
    C --> M[Active Record Models]
    S --> M
    M --> D[(SQLite Database)]
    C --> V[ERB Views]
    V --> U
```

### Model

Models represent application data, relationships, validations and business rules.

### View

Views provide user interfaces for browsing items, submitting claims, managing found property and performing administrative operations.

### Controller

Controllers handle HTTP requests, authentication, authorization, data processing and responses.

### Service Layer

Service objects can encapsulate multi-step business operations, such as claim submission, to maintain consistency between related database records.

## 7. Database Design

The main database entities are:

| Model | Responsibility |
|---|---|
| `User` | Stores account information, password digests, roles and facility assignments. |
| `Facility` | Represents a university facility responsible for found property. |
| `Item` | Stores found item details, category, facility and status. |
| `Claim` | Stores ownership claims, supporting evidence and claim status. |
| `CollectionRecord` | Records the collection of an item associated with an approved claim. |
| `AuditLog` | Records relevant system activities for accountability. |

### Entity Relationship Diagram

```mermaid
erDiagram
    FACILITY ||--o{ ITEM : contains
    FACILITY o|--o{ USER : assigns
    USER ||--o{ CLAIM : submits
    ITEM ||--o{ CLAIM : receives
    CLAIM ||--o| COLLECTION_RECORD : results_in
    USER ||--o{ COLLECTION_RECORD : confirms
    USER ||--o{ AUDIT_LOG : performs
    ITEM ||--o{ AUDIT_LOG : has
```

## 8. Installation and Setup

### Prerequisites

Ensure the following software is installed:

- Git
- Ruby, using the version specified in `.ruby-version`
- Bundler
- SQLite3

GitHub Codespaces can also be used as the development environment.

### Step 1: Clone the Repository

```bash
git clone https://github.com/Ezrace/2627sem1-CSCI3100Project-Group24.git
cd 2627sem1-CSCI3100Project-Group24
```

### Step 2: Install Dependencies

```bash
bundle install
```

### Step 3: Prepare the Database

```bash
bin/rails db:prepare
bin/rails db:migrate
bin/rails db:seed
```

The seed file creates demonstration facilities, user accounts and found items.

### Step 4: Start the Rails Server

```bash
bin/rails server -b 0.0.0.0 -p 3000
```

For local development, open:

http://localhost:3000

For GitHub Codespaces, open the forwarded port 3000 URL using the Ports tab.

### Step 5: Verify the Application

The homepage should display the public found item listing.

Use one of the demonstration accounts below to access role-specific functionality.

## 9. Demonstration Accounts

The following fictional accounts are created by the database seed file.

| Role | Email | Facility |
|---|---|---|
| Claimant | claimant@example.com | Not applicable |
| Staff | library.staff@example.com | University Library |
| Staff | sports.staff@example.com | Sports Centre |
| Administrator | admin@example.com | System-wide |

Default development password:

```text
DemoOnly123!
```

These credentials are intended for local development and demonstration only.

A custom demonstration password can be supplied when creating the seed accounts:

```bash
DEMO_PASSWORD='your-demo-password' bin/rails db:seed
```

Existing accounts are not automatically assigned a new password when the seed command is repeated.

Production demonstration credentials must be configured securely through environment variables and must not reuse the default development password.

### Sample Found Items

| Item | Facility |
|---|---|
| Black Wireless Earbuds | University Library |
| Blue Umbrella | University Library |
| Water Bottle | Sports Centre |
| Sports Jacket | Sports Centre |

All demonstration data is synthetic.

## 10. Application Routes

The application uses RESTful routes and role-specific namespaces.

| HTTP Method | Route | Purpose |
|---|---|---|
| GET | `/` | Application homepage |
| GET | `/items` | Browse found items |
| GET | `/items/:id` | View item details |
| GET | `/login` | Login page |
| POST | `/login` | Authenticate user |
| DELETE | `/logout` | End user session |
| GET | `/register` | Registration page |
| POST | `/register` | Create account |
| GET | `/staff` | Staff dashboard |
| GET | `/staff/items` | Manage found items |
| GET | `/staff/items/new` | Register found item |
| POST | `/staff/items` | Create found item |
| GET | `/staff/claims` | Review claims |
| PATCH | `/staff/claims/:id` | Update claim status |
| POST | `/staff/collections` | Confirm collection |
| GET | `/admin` | Administrator dashboard |
| GET | `/admin/users` | Manage users |
| GET | `/admin/facilities` | Manage facilities |
| GET | `/admin/audit_logs` | Review audit records |

Some administrative routes require completion or integration of their corresponding controllers and views.

To inspect all routes available in the current branch:

```bash
bin/rails routes
```

## 11. Testing

The project adopts Test-Driven Development (TDD) and Behaviour-Driven Development (BDD) practices using RSpec and Cucumber.

### Prepare the Test Database

```bash
RAILS_ENV=test bin/rails db:prepare
```

### Run RSpec Tests

```bash
bundle exec rspec
```

For detailed test output:

```bash
bundle exec rspec --format documentation
```

### Run Cucumber Tests

```bash
bundle exec cucumber
```

### Run Rails Tests

```bash
bin/rails test
```

### Run Rails System Tests

```bash
bin/rails test:system
```

### Testing Scope

The testing strategy covers:

- Model validations and database relationships.
- User authentication and session management.
- Role-based authorization.
- Facility-level access restrictions.
- Item creation and management.
- Ownership claim submission.
- Duplicate claim prevention.
- Claim approval and rejection.
- Collection confirmation.
- Protection of sensitive claimant information.
- End-to-end user workflows.

### Test Coverage

SimpleCov is included as a test dependency for measuring Ruby code coverage.

When SimpleCov is configured and enabled, the generated coverage report can be accessed at:

```text
coverage/index.html
```

Final test counts and coverage percentages should be recorded after executing the complete test suite on the submission branch.

## 12. Continuous Integration

GitHub Actions is configured to perform automated checks when changes are pushed to the main branch or submitted through pull requests.

The existing CI workflow includes:

- Ruby security scanning using Brakeman.
- Dependency vulnerability scanning using Bundler Audit.
- JavaScript dependency auditing.
- Code style checking using RuboCop.
- Rails automated tests.
- Rails system tests.

RSpec and Cucumber should also be executed explicitly and incorporated into the CI workflow before final submission.

### Local Code Quality Checks

```bash
bin/rubocop
bin/brakeman --no-pager
bin/bundler-audit
bin/importmap audit
```

The latest workflow results can be viewed in the Actions tab of the GitHub repository.

## 13. Security and Privacy

The system is designed to protect user information and restrict unauthorized access.

Security measures include:

- Password hashing using BCrypt.
- Session-based authentication.
- Session reset during login and logout.
- Role-based authorization.
- Facility-level access restrictions.
- Rails authenticity token validation.
- Strong parameters for submitted form data.
- Restricted access to ownership evidence and claimant contact information.
- Environment variables for sensitive production configuration.
- Audit records for important system activities.

Users should not enter real personal information, confidential ownership evidence or actual university account credentials into the demonstration system.

## 14. Agile Development and Collaboration

The project applies software engineering principles introduced in CSCI3100.

### Development Approach

- Incremental development of user stories.
- Separation of application features into development tasks.
- Feature branches for parallel development.
- Git commits to track implementation changes.
- Integration and review of group members' contributions.
- Automated testing and continuous integration.
- Refactoring and maintenance throughout development.

### Git Workflow

Create a feature branch:

```bash
git switch -c feature/feature-name
```

Implement and test the feature:

```bash
git add .
git commit -m "Implement feature description"
```

Push the branch:

```bash
git push -u origin feature/feature-name
```

Create a pull request and review the changes before merging into the main branch.

## 15. Project Structure

```text
2627sem1-CSCI3100Project-Group24/
├── app/
│   ├── controllers/
│   ├── models/
│   ├── views/
│   ├── helpers/
│   └── assets/
├── config/
│   ├── environments/
│   └── routes.rb
├── db/
│   ├── migrate/
│   ├── schema.rb
│   └── seeds.rb
├── spec/
├── features/
├── test/
├── .github/
│   └── workflows/
├── Gemfile
├── Gemfile.lock
└── README.md
```

The exact directory contents may vary between development branches.

## 16. Deployment

The application is designed to run in a Ruby on Rails-compatible hosting environment.

Production deployment requires:

1. A compatible Ruby runtime and application dependencies.
2. Secure configuration of application credentials.
3. Persistent database storage.
4. Database preparation and migrations.
5. Asset compilation.
6. HTTPS configuration.
7. Verification of authentication and authorization.
8. Verification of the complete lost and found workflow.

## 17Testing and Continuous Integration

### Testing Strategy

The CUHK Lost and Found system uses RSpec for model and request testing, Cucumber for behaviour-driven acceptance testing, and SimpleCov for measuring line and branch coverage.

The testing strategy focuses on business logic, authentication, authorization, data integrity, and the complete lost-and-found workflow.

### Automated Test Results

The complete RSpec and Cucumber test suites were executed successfully.

| Testing metric | Result |
|---|---:|
| RSpec examples | 94 |
| RSpec failures | 0 |
| RSpec pending examples | 0 |
| Cucumber scenarios | 19 |
| Cucumber scenarios passed | 19 |
| Cucumber pending scenarios | 0 |
| Cucumber steps passed | 103 / 103 |
| Combined line coverage | 87.71% (400 / 456) |
| Combined branch coverage | 66.90% (95 / 142) |

All implemented automated tests passed. The coverage measurements were generated by SimpleCov by combining the RSpec and Cucumber test suites.

Some dependency deprecation warnings remain, but they do not affect the current test results.

The HTML coverage report is available at `coverage/index.html` after executing both test suites.

### Acceptance Testing

The Cucumber acceptance scenarios cover the following user stories:

| Feature | Test file |
|---|---|
| User authentication | `features/authentication.feature` |
| Browsing and searching found items | `features/browse_items.feature` |
| Ownership claim submission | `features/claim_submission.feature` |
| Staff found-item management | `features/manage_found_items.feature` |
| Claim approval and rejection | `features/claim_review.feature` |
| Item collection | `features/item_collection.feature` |
| Role-based access control | `features/access_control.feature` |

### Continuous Integration

GitHub Actions is used to automate testing and software quality checks. The workflow configuration is located at `.github/workflows/ci.yml`.

- [Final CI run](https://github.com/Ezrace/2627sem1-CSCI3100Project-Group24/actions/runs/48797277752)
- [Tested source code](https://github.com/Ezrace/2627sem1-CSCI3100Project-Group24/tree/a3848020ee7b6a3155c067e1e539636a78f4ddef)

The CI workflow provides reproducible evidence of automated testing and software quality checks.

### Reproducing Test Results

Install dependencies and prepare the test database:

`bundle install`

`RAILS_ENV=test bin/rails db:prepare`

Run the RSpec test suite:

`bundle exec rspec`

Run the Cucumber acceptance scenarios:

`bundle exec cucumber`

SimpleCov generates an HTML coverage report at `coverage/index.html`. Line coverage measures executed lines of application code, while branch coverage measures executed conditional paths.

The coverage report can also be obtained from the GitHub Actions artifacts when available.

### Testing Limitations

Automated tests cover the main application workflows and access-control rules. Code coverage does not guarantee the absence of defects. Manual browser testing is also used to verify the interaction between claimant, facility staff, and administrator accounts.

## 18. Team Members and Contributions

**Group 24 — CSCI3100 Software Engineering**

| Member | Student ID | Main Contributions |
|---|---|---|
| Li Shun To | 1155234617 | Project Foundation, Authentication and item search, Claimant Functionality |
| Choy Tsz Yeung | 1155235206 | Manage Github Repository, Implement Staff and Admin Functionality |


Individual contributions should be documented according to the actual implementation work, Git history, testing activities and project documentation.

## 19. AI Assistance

Generative AI tools were used to assist with software development activities, including understanding Rails concepts, generating implementation suggestions, debugging errors and preparing documentation.

AI-generated suggestions should be reviewed, adapted and tested by the group members before inclusion in the final application.

The group is responsible for the correctness, security and academic integrity of the submitted project.

## 20. Future Improvements

Potential extensions include:

- Email notifications for claim status changes.
- Image uploads for found items.
- Integration with university authentication services.
- Improved search and filtering capabilities.
- Automated reminders for uncollected items.
- Reporting and analytics dashboards.
- Improved accessibility and mobile responsiveness.

## 21. Acknowledgements

Developed as part of CSCI3100 Software Engineering at The Chinese University of Hong Kong.

The project applies course concepts including Software as a Service, MVC architecture, RESTful routing, Agile development, Test-Driven Development, Behaviour-Driven Development, software maintenance and team collaboration.

---

**CUHK Lost and Found System — CSCI3100 Group 24**

For academic demonstration purposes only.
