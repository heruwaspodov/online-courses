# Online Courses Application

This README documents the steps necessary to get the application up and running.

## Ruby Version

This application uses Ruby 3.2.2

## System Dependencies

* Ruby 3.2.2
* PostgreSQL
* Docker (optional, but recommended)

## Configuration

### Environment Variables

Create a `.env` file in the root directory with the following content:

```
DATABASE_URL=postgresql://postgres:password@localhost:5432/online_courses_development
```

## Database Creation

This application uses PostgreSQL. You can run it using Docker with the provided docker-compose file:

```bash
docker-compose up -d
```

Or you can set up PostgreSQL locally.

## How to Run the Application

### With Docker (Recommended)

1. Build and start the services:
   ```bash
   docker-compose up -d
   ```

2. Run database migrations:
   ```bash
   docker-compose exec web rails db:create db:migrate
   ```

3. Access the application at `http://localhost:3000`

### Without Docker

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Create and migrate the database:
   ```bash
   rails db:create db:migrate
   ```

3. Start the server:
   ```bash
   rails server
   ```

## How to Run the Test Suite

```bash
# Run all tests
rspec

# Run tests with documentation format
rspec -f d
```

## Code Quality Checks

### RuboCop

To check for code style issues:
```bash
rubocop
```

To automatically fix issues:
```bash
rubocop -A
```

## API Endpoints

### Authentication

#### User Registration
Create a new user account.

**Endpoint:** `POST /api/users`

**Request:**
```bash
curl -X POST "http://localhost:3000/api/users" \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "user@example.com",
      "password": "password123",
      "first_name": "John",
      "last_name": "Doe"
    }
  }'
```

**Response:**
```json
{
  "data": {
    "token": "eyJhbGciOiJIUzI1NiJ9...",
    "user": {
      "id": 1,
      "email": "user@example.com",
      "first_name": "John",
      "last_name": "Doe",
      "role": "user",
      "created_at": "2025-09-18T08:00:00.000Z",
      "updated_at": "2025-09-18T08:00:00.000Z"
    }
  }
}
```

#### User Login
Authenticate and receive a JWT token.

**Endpoint:** `POST /api/auth/login`

**Request:**
```bash
curl -X POST "http://localhost:3000/api/auth/login" \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123"
  }'
```

**Response:**
```json
{
  "data": {
    "token": "eyJhbGciOiJIUzI1NiJ9...",
    "user": {
      "id": 1,
      "email": "user@example.com",
      "first_name": "John",
      "last_name": "Doe",
      "role": "user",
      "created_at": "2025-09-18T08:00:00.000Z",
      "updated_at": "2025-09-18T08:00:00.000Z"
    }
  }
}
```

#### User Logout
Logout (stateless, no server-side token invalidation).

**Endpoint:** `DELETE /api/auth/logout`

**Request:**
```bash
curl -X DELETE "http://localhost:3000/api/auth/logout" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9..."
```

**Response:**
```json
{
  "data": {
    "message": "Logged out successfully"
  }
}
```

#### Get User Profile
Retrieve the current user's profile information.

**Endpoint:** `GET /api/profile`

**Request:**
```bash
curl -X GET "http://localhost:3000/api/profile" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9..."
```

**Response:**
```json
{
  "data": {
    "id": 1,
    "email": "user@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "role": "user",
    "created_at": "2025-09-18T08:00:00.000Z",
    "updated_at": "2025-09-18T08:00:00.000Z"
  }
}
```

### Courses

#### List Courses
Retrieve a paginated list of courses.

**Endpoint:** `GET /api/courses?page=1&limit=10[&q=search_term][&user_id=1]`

**Request:**
```bash
curl -X GET "http://localhost:3000/api/courses?page=1&limit=10" \
  -H "Accept: application/json"
```

**Response:**
```json
{
  "data": [
    {
      "id": "1",
      "type": "course",
      "attributes": {
        "id": 1,
        "title": "Introduction to Programming",
        "description": "Learn the basics of programming",
        "capacity": 100,
        "created_at": "2025-09-18T08:00:00.000Z",
        "updated_at": "2025-09-18T08:00:00.000Z",
        "progress_percentage": 0
      }
    }
  ],
  "meta": {
    "current_page": 1,
    "next_page": null,
    "prev_page": null,
    "total_pages": 1,
    "total_count": 1
  }
}
```

#### Get Course Details
Retrieve details of a specific course.

**Endpoint:** `GET /api/courses/:id[?user_id=1]`

**Request:**
```bash
curl -X GET "http://localhost:3000/api/courses/1" \
  -H "Accept: application/json"
```

**Response:**
```json
{
  "data": {
    "id": "1",
    "type": "course",
    "attributes": {
      "id": 1,
      "title": "Introduction to Programming",
      "description": "Learn the basics of programming",
      "capacity": 100,
      "created_at": "2025-09-18T08:00:00.000Z",
      "updated_at": "2025-09-18T08:00:00.000Z",
      "progress_percentage": 0
    }
  }
}
```

#### Create Course
Create a new course (Admin only).

**Endpoint:** `POST /api/courses`

**Request:**
```bash
curl -X POST "http://localhost:3000/api/courses" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9..." \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{
    "course": {
      "title": "Advanced JavaScript",
      "description": "Deep dive into JavaScript concepts",
      "capacity": 50
    }
  }'
```

**Response:**
```json
{
  "data": {
    "id": "2",
    "type": "course",
    "attributes": {
      "id": 2,
      "title": "Advanced JavaScript",
      "description": "Deep dive into JavaScript concepts",
      "capacity": 50,
      "created_at": "2025-09-18T09:00:00.000Z",
      "updated_at": "2025-09-18T09:00:00.000Z",
      "progress_percentage": 0
    }
  }
}
```

#### Update Course
Update an existing course (Admin only).

**Endpoint:** `PATCH /api/courses/:id`

**Request:**
```bash
curl -X PATCH "http://localhost:3000/api/courses/2" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9..." \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{
    "course": {
      "title": "Advanced JavaScript Concepts",
      "description": "Deep dive into advanced JavaScript concepts",
      "capacity": 75
    }
  }'
```

**Response:**
```json
{
  "data": {
    "id": "2",
    "type": "course",
    "attributes": {
      "id": 2,
      "title": "Advanced JavaScript Concepts",
      "description": "Deep dive into advanced JavaScript concepts",
      "capacity": 75,
      "created_at": "2025-09-18T09:00:00.000Z",
      "updated_at": "2025-09-18T09:30:00.000Z",
      "progress_percentage": 0
    }
  }
}
```

#### Delete Course
Delete a course (Admin only).

**Endpoint:** `DELETE /api/courses/:id`

**Request:**
```bash
curl -X DELETE "http://localhost:3000/api/courses/2" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiJ9..." \
  -H "Accept: application/json"
```

**Response:**
```json
{
  "data": {
    "message": "Course deleted successfully"
  }
}
```

### Authorization Notes

- **Public Endpoints:** Course listing (`GET /api/courses`) and course details (`GET /api/courses/:id`) are publicly accessible.
- **Authenticated Endpoints:** User profile (`GET /api/profile`) requires a valid JWT token.
- **Admin Only Endpoints:** Course creation (`POST /api/courses`), course updates (`PATCH /api/courses/:id`), and course deletion (`DELETE /api/courses/:id`) require both authentication and admin privileges.
  - Non-authenticated requests to these endpoints will receive a `401 Unauthorized` response.
  - Authenticated requests from non-admin users will receive a `403 Forbidden` response.

## Services

* PostgreSQL database
