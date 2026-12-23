package web.service;

import java.util.List;

import org.springframework.stereotype.Service;

import web.service.models.Point;
import web.service.models.Statistics;

@Service
public abstract class HistoryService {
    protected abstract List<Point> getHistory();

    protected abstract void clearHistory();

    protected abstract void addToHistory(Point element);

    protected abstract Statistics getStatistics();
}
