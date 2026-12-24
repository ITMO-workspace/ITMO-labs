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

    private boolean inArea(double x, double y, double r) {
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

    public synchronized List<Point> getResults() {
        return historyService.getHistory();
    }

    public synchronized void check(String xStr, String yStr, String rStr) throws InvalidEntryException {
        try {
            Double x = Double.parseDouble(xStr.replace(',', '.'));
            Double y = Double.parseDouble(yStr.replace(',', '.'));
            Double r = Double.parseDouble(rStr.replace(',', '.'));

            System.out.println(String.format("pending: x=%f, y=%f, r=%f", x, y, r));

            boolean result = inArea(x, y, r);
            String currentTime = LocalDateTime.now().format(DateFormats.DATE_TIME);
            historyService.addToHistory(new Point(x, y, r, result, currentTime));   
        } catch (Exception e) {
            System.err.println(e.getMessage());
            throw new InvalidEntryException(String.format("x=%f, y=%f, r=%f", xStr, yStr, rStr));
        }
    }

    public synchronized void clear() {
        historyService.clearHistory();
    }

    public synchronized Statistics getStatistics() {
        return historyService.getStatistics();
    }
}