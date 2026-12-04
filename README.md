**Review copy:** Start with [START-HERE.md](START-HERE.md) before connecting a database.

# Dorm Manager

Dorm Manager is a web-based household management application designed to help roommates organize shared responsibilities, coordinate activities, communicate, and manage household expenses through a centralized platform.

Built using HTML, CSS, JavaScript, and Supabase, Dorm Manager provides a responsive interface accessible from desktop and mobile devices without requiring local software installation.

## Live Application

**Website:** https://lindah5165.github.io/dorm-manager/

## Features

### Account and Household Management

- Email and password registration and authentication.
- Create a household or join an existing household using a unique invite code.
- View household members and manage household information.
- Edit personal profile information.
- Reset a forgotten password by email from login or settings.
- Transfer ownership, leave a household, remove members, and delete your own account.
- Automatically hide household-specific navigation until a user creates or joins a household.

### Dashboard

- Personalized household overview.
- Assigned and outstanding chores.
- Upcoming calendar events.
- Outstanding household shopping items.
- Recent household announcements.
- Household membership statistics.
- Automatic overdue chore indicators.

### Calendar and Tasks

- Create, edit, and delete household calendar events.
- Assign chores to individual household members.
- Set chore due dates and recurrence preferences.
- Track chore completion status.
- Automatically identify overdue incomplete chores.
- Display overdue chores on both the dashboard and chore management page.

### Household Needs

- Shared household shopping list.
- Assign the next planned buyer for household supplies.
- Track which household member last purchased an item.
- Maintain household purchase history.
- Moving-in checklist organized by room.
- Track moving-in checklist completion progress.
- Shared wishlist with external product links.

### Communication

- Shared household messaging.
- Household announcements.
- Household suggestions with an optional anonymous display name.
- Centralized communication accessible to household members.

### Expenses

- Record shared household expenses.
- Assign expenses to the household member who paid.
- Categorize expenses.
- Track expense dates and descriptions.
- View total recorded household spending.
- Split new bills equally, view what you owe, and confirm repayments as the payer.

### Notification Center

- Integrated notification bell with an active notification counter.
- Personal overdue chore reminders.
- Upcoming chore reminders.
- Upcoming household calendar event reminders.
- Recent household announcement notifications.
- Clickable notifications that navigate to the corresponding application section.
- Notifications automatically update when application pages are rendered.
- Notification center remains hidden until a user joins or creates a household.

### User Interface and Accessibility

- Light and dark mode support.
- Theme preferences saved locally between browser sessions.
- Responsive desktop and mobile layouts.
- Dynamic navigation based on household membership.
- Color-coded status indicators.
- Centralized forms for creating and editing records.

### Security

- Supabase email and password authentication.
- PostgreSQL Row Level Security (RLS).
- Household-based access restrictions for shared records.
- Database-backed household membership verification.
- Remote Procedure Calls (RPC) for household creation and joining.
- Browser-compatible Supabase public API key.

## Technology Stack

| Component | Technology |
|---|---|
| Frontend | HTML5 |
| Styling | CSS3 |
| Application Logic | Vanilla JavaScript |
| Database | Supabase PostgreSQL |
| Authentication | Supabase Auth |
| Database Security | Row Level Security |
| Database Functions | PostgreSQL RPC |
| Hosting | GitHub Pages |
| Version Control | Git and GitHub |
| Local Preferences | Browser localStorage |

## Project Structure

```text
dorm-manager/
│
├── README.md
├── app.js
├── config.js
├── index.html
├── style.css
├── supabase.sql
```

| File | Description |
|---|---|
| index.html | Main application structure, authentication interface, navigation, and notification center. |
| style.css | Application styling, responsive layouts, dark mode, notification styling, and status indicators. |
| app.js | Application logic, authentication, database operations, navigation, notifications, and household management. |
| config.js | Supabase project URL and public API key. |
| supabase.sql | Database schema, tables, security policies, and database functions. |
| README.md | Project documentation, installation instructions, and testing procedures. |

## Installation and Configuration

Dorm Manager does not require compilation, package installation, or a dedicated application server. The application runs directly in a modern web browser and communicates with Supabase for authentication and shared data storage.

### 1. Create a Supabase Project

1. Navigate to https://supabase.com.
2. Create a Supabase account and a new project.
3. Open the SQL Editor in the Supabase dashboard.
4. Open the provided `supabase.sql` file.
5. Copy the entire file into a new SQL query.
6. Execute the query, then run `migrations/001-roommates.sql` in a second query. For a test database that already has the original schema, run only the migration.
7. Navigate to the project API settings.
8. Copy the project URL and public API key.

This setup is only required when creating a new application database. Existing deployments do not need to repeat the database initialization process.

### 2. Configure the Application

Edit the included placeholder `config.js` in your test copy.

Update the configuration with the appropriate Supabase project information:

```javascript
window.DORM_CONFIG = {
    SUPABASE_URL: "https://YOUR-PROJECT.supabase.co",
    SUPABASE_ANON_KEY: "YOUR_SUPABASE_PUBLIC_KEY"
};
```

The Supabase public or publishable key is intended for browser use when appropriate database security policies are enabled.

**Never include a Supabase service-role key, secret API key, or database password in frontend application files.**

### 3. Run Locally

The application can be served locally using Python's built-in HTTP server.

Open a terminal in the project directory and execute:

```bash
python -m http.server 8000
```

Open the following address in a web browser:

```text
http://localhost:8000
```

Alternatively, the application can be served using the Live Server extension for Visual Studio Code.

An active internet connection is required to communicate with Supabase and load the Supabase JavaScript library.

### 4. Deploy Using GitHub Pages

1. Create or open the GitHub repository.
2. Upload all required application files to the repository root.
3. Commit the changes.
4. Navigate to repository Settings.
5. Select Pages.
6. Configure GitHub Pages to deploy from the appropriate branch and root directory.
7. Wait for the deployment to complete.
8. Open the generated GitHub Pages URL.

When updating JavaScript or CSS files, increment their version parameters in `index.html` when necessary to prevent browsers from loading outdated cached files.

## Database Structure

Dorm Manager uses the following database tables:

| Table | Purpose |
|---|---|
| profiles | Stores user profile information. |
| households | Stores household information and invite codes. |
| household_members | Associates users with households. |
| chores | Stores chore assignments, due dates, and completion information. |
| events | Stores household calendar events. |
| shopping_items | Stores shared shopping list items. |
| shopping_purchases | Stores household purchase history. |
| moving_items | Stores moving-in checklist items. |
| wishlist_links | Stores shared wishlist links. |
| expenses | Stores household expense records. |
| announcements | Stores household announcements. |
| suggestions | Stores household suggestions. |
| messages | Stores household messages. |
| household_contacts | Stores useful household contact information. |

Household-specific records are associated with a household identifier. Row Level Security policies restrict access to authorized household members.

## Application Testing

The following procedures can be used to verify application functionality.

| Test | Expected Result |
|---|---|
| Register a new account | User account is created successfully. |
| Log in | User is authenticated and directed to the dashboard. |
| Log in without a household | Household-specific navigation and notifications remain hidden. |
| Create a household | Household is created and shared features become available. |
| Join using an invite code | User gains access to the existing household. |
| Add a calendar event | Event appears in the household calendar. |
| Assign a chore | Chore appears in the household task list. |
| Create an incomplete chore with a past due date | Chore displays an overdue indicator. |
| Assign an overdue chore to the current user | Overdue chore appears in the notification center and, when listed, on the dashboard. |
| Complete a chore | Chore displays its completed status and no longer generates overdue reminders. |
| Create an upcoming event | Event appears in the notification center when within the reminder period. |
| Post an announcement | Announcement appears in communication and recent notifications. |
| Select a notification | Application navigates to the corresponding section. |
| Add a shopping item | Item appears in the household shopping list. |
| Mark a shopping item purchased | Last buyer and purchase history are updated. |
| Add an expense | Expense appears in the expense table and spending total. |
| Send a household message | Message appears in household communication. |
| Toggle dark mode | Application switches between light and dark themes. |
| Refresh the browser | Selected theme preference is retained. |
| Access from a mobile device | Application adjusts to the available screen size. |
| Log out | User returns to the authentication screen. |

For classroom demonstrations, use dedicated test accounts and fictional household information.

## Current Limitations

- Each user can currently belong to one household.
- Calendar includes a month view.
- Chore recurrence preferences can be recorded, but recurring chores are not automatically generated or reassigned.
- Notifications are generated from existing household records and refresh when application pages are rendered.
- Background push notifications and persistent notification read receipts are not currently supported.
- Household messages refresh when the communication page is rendered rather than through live subscriptions.
- Anonymous suggestions hide the author's displayed name but do not provide complete database-level anonymity.
- New expenses can be split equally; old expenses remain spending records. Repayments are recorded manually, with no money transfer.
- The application requires internet access and an available Supabase project.

## Future Development

Potential improvements include:

- Automatic recurring chore generation.
- Automatic chore rotation between household members.
- Custom shares for selected roommates.
- Household points and rewards system.
- Household contribution leaderboard.
- Household voting and polls.
- Interactive chore wheel.
- Real-time messaging.
- Direct messages between household members.
- Notification preferences and push notifications.
- Household rules and agreements.
- Document and file uploads.
- Household spending analytics.
- Progressive Web App (PWA) support.

## Development Team

**CPSC 4910 Capstone Project | Fall 2026 | Team 1**

| Team Member | Role |
|---|---|
| Paul Elswick | Project Manager |
| Linda Huynh | Scrum Master |
| Dean Holsomback | Developer |
| Lun Mayes | Developer |
| Samuel Whitlock | Developer |

## Project Purpose

Dorm Manager was developed as a Computer Science capstone project to demonstrate practical software engineering, database management, web application development, authentication, security, project management, and collaborative development.

The application aims to simplify shared living arrangements by providing roommates with a single platform for managing everyday household responsibilities.
