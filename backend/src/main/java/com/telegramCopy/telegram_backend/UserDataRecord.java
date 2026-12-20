package com.telegramCopy.telegram_backend;

import java.time.LocalDate;

public record UserDataRecord(
        String userFullName,
        int userAge,
        String ID,
        LocalDate BD,
        String photo
) {}
