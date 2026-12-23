package web.service.util;

import java.time.format.DateTimeFormatter;

public final class DateFormats {
    public static final DateTimeFormatter DATE_TIME = DateTimeFormatter.ofPattern("dd.MM.yyyy HH:mm:ss");

    private DateFormats() {}
}