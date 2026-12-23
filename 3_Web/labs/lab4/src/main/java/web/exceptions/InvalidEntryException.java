package web.exceptions;

public class InvalidEntryException extends Exception {
    public InvalidEntryException(String msg) {
        super("Получены некорректные данные: " + msg);
    }
}
