package web.service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.web.context.ServletContextAware;

import jakarta.servlet.ServletContext;
import web.service.models.Statistics;
import web.service.util.DateFormats;
import web.service.models.Point;

@Service
public class ContextHistoryService extends HistoryService implements ServletContextAware {
    private ServletContext context;
    private final String entriesAttrName = "entries";
    private final String lastClearedAttrName = "lastClearedAt";

    @Override
    public synchronized void setServletContext(ServletContext servletContext) {
        this.context = servletContext;
    }

    @Override
    public synchronized List<Point> getHistory() {
        return List.copyOf(getHistoryObj());
    }

    private synchronized List<Point> getHistoryObj() {
        List<Point> entries = (List<Point>) context.getAttribute(entriesAttrName);
        if (entries == null) {
            entries = new ArrayList<Point>();
            context.setAttribute(entriesAttrName, entries);
        }
        return entries;
    }

    @Override
    public synchronized void clearHistory() {
        context.removeAttribute(entriesAttrName);
        context.setAttribute(lastClearedAttrName, LocalDateTime.now());
    }

    @Override
    public synchronized void addToHistory(Point entry) {
        getHistoryObj().add(entry);
    }

    @Override
    public synchronized Statistics getStatistics() {
        List<Point> entries = getHistory();
        int hits = 0;
        for (Point entry : entries) {
            if (entry.inArea()) hits++;
        }
        LocalDateTime cleared = (LocalDateTime) context.getAttribute("lastClearedAt");

        int total = entries.size();
        return new Statistics(total,
            hits,
            total - hits, 
            cleared == null ? null : cleared.format(DateFormats.DATE_TIME)
        );
    }

}
