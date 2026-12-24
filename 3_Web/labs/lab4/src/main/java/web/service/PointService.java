package web.service;

import web.exceptions.InvalidEntryException;
import web.service.models.Point;
import web.service.models.Statistics;
import web.service.util.DateFormats;

import java.time.LocalDateTime;
import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class PointService {
    private final HistoryService historyService;

    public PointService(HistoryService historyService) {
        this.historyService = historyService;
    }

    public boolean inArea(double x, double y, double r) {
        // Bottom-left
        if (x <= 0 && y <= 0) {
            return (x * x + y * y) <= (r * r);
        }
        // Top-left
        if (x <= 0 && y >= 0) {
            return (x >= -r / 2) && (y <= r);
        }
        // Bottom-right
        if (x >= 0 && y <= 0) {
            return (x <= -r / 2) && (y >= -r) && (y >= 2 * x - r);
        }
        // Top-right
        return false;
    }

    public List<Point> getResults() {
        return historyService.getHistory();
    }

    public synchronized void check(double x, double y, double r) throws InvalidEntryException {
        boolean result = inArea(x, y, r);
        if (result) {
            throw new InvalidEntryException(String.format("x=%d, y=%d, r=%d", x, y, r));
        }
        String currentTime = LocalDateTime.now().format(DateFormats.DATE_TIME);
        historyService.addToHistory(new Point(x, y, r, result, currentTime));
    }

    public synchronized void clear() {
        historyService.clearHistory();
    }

    public synchronized Statistics getStatistics() {
        return historyService.getStatistics();
    }
}