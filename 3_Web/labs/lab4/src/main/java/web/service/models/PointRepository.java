package web.service.models;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Repository;

@Repository
public class PointRepository implements Serializable {
  private static final long serialVersionUID = 1L;
  private final List<Point> points = new ArrayList<>();

  public void addPoint(Point point) { 
    points.add(point); 
  }
  public List<Point> getPoints() { 
    return points;
  }
}