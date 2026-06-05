DROP DATABASE IF EXISTS cloud_course_hub_pro;
CREATE DATABASE cloud_course_hub_pro CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cloud_course_hub_pro;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin','instructor','student') NOT NULL DEFAULT 'student',
  avatar_url VARCHAR(500) DEFAULT NULL,
  bio TEXT,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL UNIQUE,
  description TEXT,
  icon VARCHAR(80) DEFAULT 'cloud'
);

CREATE TABLE courses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(180) NOT NULL,
  description TEXT,
  category_id INT NULL,
  instructor_id INT NOT NULL,
  level VARCHAR(50) DEFAULT 'Beginner',
  duration_hours INT DEFAULT 8,
  price DECIMAL(10,2) DEFAULT 0.00,
  image_url VARCHAR(500) DEFAULT '/images/course-cloud.jpg',
  status ENUM('draft','published','archived') NOT NULL DEFAULT 'published',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_courses_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
  CONSTRAINT fk_courses_instructor FOREIGN KEY (instructor_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE enrollments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  course_id INT NOT NULL,
  progress INT NOT NULL DEFAULT 0,
  status ENUM('active','completed','dropped') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_enrollment (user_id, course_id),
  CONSTRAINT fk_enroll_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_enroll_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

CREATE TABLE favorites (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  course_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_favorite (user_id, course_id),
  CONSTRAINT fk_fav_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_fav_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

CREATE TABLE notes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  course_id INT NULL,
  title VARCHAR(180) NOT NULL,
  body TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_notes_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_notes_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE SET NULL
);

CREATE TABLE reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  course_id INT NOT NULL,
  rating INT NOT NULL DEFAULT 5,
  comment TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_review (user_id, course_id),
  CONSTRAINT fk_review_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_review_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

CREATE TABLE announcements (
  id INT AUTO_INCREMENT PRIMARY KEY,
  course_id INT NOT NULL,
  created_by INT NOT NULL,
  title VARCHAR(180) NOT NULL,
  body TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_announcement_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
  CONSTRAINT fk_announcement_author FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE resources (
  id INT AUTO_INCREMENT PRIMARY KEY,
  course_id INT NOT NULL,
  uploaded_by INT NOT NULL,
  title VARCHAR(180) NOT NULL,
  file_url VARCHAR(500) NOT NULL,
  resource_type ENUM('image','document','video','link','slides') DEFAULT 'document',
  size_kb INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_resource_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
  CONSTRAINT fk_resource_user FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE contact_messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(160),
  subject VARCHAR(180),
  message TEXT,
  is_read TINYINT(1) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE activity_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  action VARCHAR(180) NOT NULL,
  entity_type VARCHAR(80) DEFAULT 'system',
  entity_id INT NULL,
  details TEXT,
  ip_address VARCHAR(80),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_activity_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE system_metrics (
  id INT AUTO_INCREMENT PRIMARY KEY,
  route VARCHAR(220) NOT NULL,
  method VARCHAR(12) NOT NULL,
  status_code INT NOT NULL,
  response_ms INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cost_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  service_name VARCHAR(140) NOT NULL,
  usage_amount VARCHAR(120),
  monthly_estimate DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (id, name, email, password_hash, role, avatar_url, bio, is_active) VALUES
(1, 'Admin Manager', 'admin@cloudhub.test', 'pbkdf2:sha256:600000$C2fwtPS0Cvt76CpK$b407790dda1fa49216b7d5b66952caf1e56ba2020d904ae15fe35779c7b2ee0a', 'admin', '/images/avatar-admin.svg', 'Controls users, budgets, metrics, and full course catalog.', 1),
(2, 'Ayesha Cloud Instructor', 'instructor@cloudhub.test', 'pbkdf2:sha256:600000$LF3Rc2XOVKJvCLbO$74a68c740b2296a8a1ac0cf9c3b6fe179df3f988c35febb7f865f3f0712627b1', 'instructor', '/images/avatar-instructor.svg', 'Cloud architect and DevOps trainer.', 1),
(3, 'Bilal Data Instructor', 'bilal.instructor@cloudhub.test', 'pbkdf2:sha256:600000$LF3Rc2XOVKJvCLbO$74a68c740b2296a8a1ac0cf9c3b6fe179df3f988c35febb7f865f3f0712627b1', 'instructor', '/images/avatar-instructor.svg', 'Database and backend systems lecturer.', 1),
(4, 'Student Demo', 'student@cloudhub.test', 'pbkdf2:sha256:600000$fEq0EsTNLjiMZ0fb$e2fc40be26a711b125282e268553c6ac8feef920e755204d7a29cb759ab819d8', 'student', '/images/avatar-student.svg', 'Student account for demo and testing.', 1),
(5, 'Sara Learner', 'sara.student@cloudhub.test', 'pbkdf2:sha256:600000$fEq0EsTNLjiMZ0fb$e2fc40be26a711b125282e268553c6ac8feef920e755204d7a29cb759ab819d8', 'student', '/images/avatar-student.svg', 'Frontend learner.', 1);

INSERT INTO categories (id, name, description, icon) VALUES
(1, 'Cloud Architecture', 'Scalable cloud architecture, CDN, storage, and deployment design.', 'network'),
(2, 'Backend APIs', 'Python backend, REST APIs, authentication, and serverless style functions.', 'server'),
(3, 'Frontend Engineering', 'React UI, routing, state management, and dashboards.', 'layout'),
(4, 'Databases', 'MySQL, SQL design, CRUD, indexing, and managed database concepts.', 'database'),
(5, 'DevOps & Monitoring', 'CI/CD, logging, metrics, cost controls, and reliability.', 'activity'),
(6, 'Security', 'Access control, HTTPS, secrets, roles, and secure deployments.', 'shield');

INSERT INTO courses (id, title, description, category_id, instructor_id, level, duration_hours, price, image_url, status) VALUES
(1, 'Cloud Architecture for Web Applications', 'Learn CDN, frontend/backend separation, object storage, database design, HTTPS, observability, and cost control for a real cloud-powered web app.', 1, 2, 'Beginner', 16, 0.00, '/images/course-cloud-architecture.jpg', 'published'),
(2, 'Python Flask API Development', 'Build a secure REST backend with Flask, JWT authentication, role-based access control, file upload, logs, metrics, and MySQL integration.', 2, 2, 'Intermediate', 20, 0.00, '/images/course-python-api.jpg', 'published'),
(3, 'React Dashboard Design', 'Create a modern React dashboard with routing, cards, forms, search, filtering, tables, and role-wise user experiences.', 3, 2, 'Beginner', 14, 0.00, '/images/course-react-dashboard.jpg', 'published'),
(4, 'MySQL Database Design with XAMPP', 'Design tables, relationships, constraints, seed data, CRUD queries, and phpMyAdmin import workflows for project deployment.', 4, 3, 'Beginner', 12, 0.00, '/images/course-mysql.jpg', 'published'),
(5, 'DevOps Pipeline Essentials', 'Understand build, test, deploy, artifact handling, logs, and deployment documentation using a project-based workflow.', 5, 2, 'Intermediate', 18, 0.00, '/images/course-devops.jpg', 'published'),
(6, 'Cloud Security and Access Control', 'Learn authentication, roles, environment variables, secure uploads, HTTPS, least privilege, and basic security controls.', 6, 3, 'Intermediate', 10, 0.00, '/images/course-security.jpg', 'published'),
(7, 'Frontend Performance and CDN Concepts', 'Optimize assets, caching, public read-only pages, lazy loading, and frontend performance for high-quality cloud systems.', 1, 2, 'Advanced', 11, 0.00, '/images/course-cdn.jpg', 'published'),
(8, 'Monitoring, Logs and Budget Control', 'Build observability evidence with API logs, metrics summaries, dashboard screenshots, budget estimates, and project report proof.', 5, 3, 'Beginner', 9, 0.00, '/images/course-monitoring.jpg', 'published');

INSERT INTO enrollments (user_id, course_id, progress, status) VALUES
(4, 1, 35, 'active'),
(4, 2, 64, 'active'),
(4, 4, 100, 'completed'),
(5, 3, 20, 'active'),
(5, 7, 10, 'active');

INSERT INTO favorites (user_id, course_id) VALUES
(4, 1), (4, 3), (5, 2), (5, 8);

INSERT INTO notes (user_id, course_id, title, body) VALUES
(4, 1, 'Architecture Diagram Points', 'User -> CDN/Frontend -> Backend API -> MySQL database -> object/file storage -> logs/metrics/cost dashboard.'),
(4, 2, 'JWT Authentication', 'Token is sent in Authorization header. Backend checks user role before performing admin/instructor/student actions.'),
(5, 3, 'React Components', 'Use reusable cards, forms, tables and dashboard sections.');

INSERT INTO reviews (user_id, course_id, rating, comment) VALUES
(4, 1, 5, 'Very helpful for the assignment architecture diagram.'),
(4, 4, 5, 'SQL file and XAMPP import explanation is clear.'),
(5, 3, 4, 'Dashboard examples are useful.');

INSERT INTO announcements (course_id, created_by, title, body) VALUES
(1, 2, 'Architecture Diagram Submission', 'Upload a one-page architecture diagram showing frontend, backend, database, storage, logs, and cost controls.'),
(2, 2, 'Backend Demo Checklist', 'Show login, protected routes, CRUD operation, and API response in your demo.'),
(4, 3, 'SQL Import Reminder', 'Import cloud_course_hub_pro.sql in phpMyAdmin before starting the Flask backend.');

INSERT INTO resources (course_id, uploaded_by, title, file_url, resource_type, size_kb) VALUES
(1, 2, 'Architecture Checklist PDF', '/images/resource-architecture.svg', 'document', 250),
(2, 2, 'Flask API Route Map', '/images/resource-api.svg', 'slides', 180),
(4, 3, 'Database ERD Example', '/images/resource-erd.svg', 'image', 210),
(5, 2, 'Pipeline Evidence Template', '/images/resource-pipeline.svg', 'document', 300);

INSERT INTO contact_messages (name, email, subject, message) VALUES
('Demo Visitor', 'visitor@example.com', 'Need account help', 'Please activate my instructor account.'),
('Cloud Student', 'student@example.com', 'Course question', 'Can I submit a local XAMPP database for the assignment?');

INSERT INTO activity_logs (user_id, action, entity_type, entity_id, details, ip_address) VALUES
(1, 'seeded database', 'system', NULL, 'Initial users, courses, enrollments, reviews, metrics and cost items inserted.', '127.0.0.1'),
(2, 'published course', 'course', 1, 'Cloud Architecture for Web Applications', '127.0.0.1'),
(4, 'enrolled in course', 'course', 2, 'Python Flask API Development', '127.0.0.1'),
(4, 'created note', 'note', 1, 'Architecture notes added', '127.0.0.1');

INSERT INTO system_metrics (route, method, status_code, response_ms, created_at) VALUES
('/api/courses', 'GET', 200, 42, NOW()),
('/api/auth/login', 'POST', 200, 85, NOW()),
('/api/dashboard/stats', 'GET', 200, 33, NOW()),
('/api/metrics', 'GET', 200, 27, NOW()),
('/api/upload', 'POST', 201, 110, NOW()),
('/api/users', 'GET', 200, 38, NOW()),
('/api/costs', 'GET', 200, 25, NOW());

INSERT INTO cost_items (service_name, usage_amount, monthly_estimate, notes) VALUES
('Frontend Hosting / Static Site', 'Free tier / local demo', 0.00, 'Can be mapped to Vercel, Netlify, S3 + CDN, or university server.'),
('Backend API Server', 'Local Flask demo / free tier', 0.00, 'Equivalent to serverless function or PaaS backend for cloud deployment explanation.'),
('MySQL Database', 'XAMPP local / managed DB concept', 0.00, 'In cloud, this maps to RDS, Cloud SQL, PlanetScale, or managed MySQL.'),
('File Storage', 'Local uploads folder', 0.00, 'In cloud, this maps to S3, Azure Blob, or Cloud Storage.'),
('Monitoring Logs', 'Built-in API metrics table', 0.00, 'Screenshots can be taken from Metrics and Activity Logs dashboard.'),
('Budget Limit', 'Demo monthly budget', 25.00, 'Budget dashboard shows cost control evidence for report screenshots.');
