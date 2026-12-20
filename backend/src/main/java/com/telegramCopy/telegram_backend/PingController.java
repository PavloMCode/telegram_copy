package com.telegramCopy.telegram_backend;
import java.time.Month;
import java.util.List;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.time.LocalDate;
@RestController
public class PingController {
    @GetMapping("/api/ping")
    public Map<String, String> ping() {
        return Map.of("status", "Pong!");
    }
    @GetMapping("/api/task")
    public UserDataRecord task() {
        return new UserDataRecord("Alex", 12, "12412412", LocalDate.of(2000, 10, 1), "wiejnn12");
    }
    @GetMapping("/api/users")
    public List<UserDataRecord> users() {
        return List.of(
                task(),
                new UserDataRecord("Max", 12, "222222", LocalDate.of(2002, 11, 3), "wghr")
        );
    }
}

