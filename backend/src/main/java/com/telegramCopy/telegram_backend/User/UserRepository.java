package com.telegramCopy.telegram_backend.User;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail (String email);
    Optional<User> findByPhone (String phone);
    boolean existByEmail (String email);
    boolean existByPhone (String phone);
}