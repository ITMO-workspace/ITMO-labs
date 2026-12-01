package web.daos;

import web.models.Point;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

public class PointDao implements Serializable {
  private static final long serialVersionUID = 1L;
  private final List<Point> points = new ArrayList<>();

  public void addPoint(Point point) { 
    points.add(point); 
  }
  public List<Point> getPoints() { 
    return points;
  }
}