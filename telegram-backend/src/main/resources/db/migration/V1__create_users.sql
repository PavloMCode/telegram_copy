CREATE TABLE Users (
    userID BIGSEREAL PRIMARY KEY,
    fullName VARCHAR(100) NOT NULL,
    birthday DATE,
    nickname VARCHAR(50) UNIQUE,
    phoneNumber VARCHAR(50) UNIQUE,
    description VARCHAR(300),
    email VARCHAR(100) NOT NULL UNIQUE,
    passwordHash TEXT UNIQUE,
    photo TEXT,
)