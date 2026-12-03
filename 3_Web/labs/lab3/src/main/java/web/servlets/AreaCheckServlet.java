package web.servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import web.daos.PointDao;
import web.models.Point;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/checkArea")
public class AreaCheckServlet extends HttpServlet {
  @Override
  protected void doGet(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
    processRequest(request, response);
  }

  @Override
  protected void doPost(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
    processRequest(request, response);
  }

  private void processRequest(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {

    try {
      Integer x = Integer.parseInt(request.getParameter("x"));
      Double y = Double.parseDouble(request.getParameter("y"));
      Double r = Double.parseDouble(request.getParameter("r"));
      Point point = new Point(x, y, r);

      HttpSession session = request.getSession();
      PointDao bean = (PointDao) session.getAttribute("bean");
      if (bean == null) {
        bean = new PointDao();
        session.setAttribute("bean", bean);
      }
      bean.addPoint(point);
      
      request.setAttribute("x", x);
      request.setAttribute("y", y);
      request.setAttribute("r", r);
      request.setAttribute("result", point.isInArea());
      request.getRequestDispatcher("/WEB-INF/jsp/result.jsp").forward(request, response);
    
    } catch (Exception e) {
      System.err.print(e.getMessage());
      request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
  }
}