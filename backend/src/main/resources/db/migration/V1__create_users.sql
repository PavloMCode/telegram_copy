CREATE TABLE Users (
    user_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    birthday DATE,
    nickname VARCHAR(50) UNIQUE,
    phone_number VARCHAR(50) UNIQUE,
    description VARCHAR(300),
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash TEXT UNIQUE,
    photo TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT null()
)