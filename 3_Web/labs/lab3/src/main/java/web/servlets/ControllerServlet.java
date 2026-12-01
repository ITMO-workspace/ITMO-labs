package web.servlets;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.google.gson.Gson;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/controller")
public class ControllerServlet extends HttpServlet {
  @Override
  protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
    processRequest(request, response);
  }

  @Override
  protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
    processRequest(request, response);
  }

  public void processRequest(HttpServletRequest request, HttpServletResponse response) throws IOException {
    final var INVALID_DATA_MSG = "Please set the data values in correct form.";

    try {
      String xStr = request.getParameter("x");
      String yStr = request.getParameter("y");
      String rStr = request.getParameter("r");

      if (xStr == null || yStr == null || rStr == null ||
          xStr.isEmpty() || yStr.isEmpty() || rStr.isEmpty()) {
        sendError(response, INVALID_DATA_MSG);
        return;
      }

      double y = Double.parseDouble(yStr);
      if (y < -3 || y > 5) {
        sendError(response, INVALID_DATA_MSG);
        return;
      }

      Double.parseDouble(xStr);
      double r = Double.parseDouble(rStr);
      if (r < 1 || r > 4) {
        sendError(response, INVALID_DATA_MSG);
        return;
      }

      request.getRequestDispatcher("/checkArea").forward(request, response);
    } catch (Exception e) {
      sendError(response, INVALID_DATA_MSG);
    }
  }

  private void sendError(HttpServletResponse response, String errorMessage) throws IOException {
    var json = new Gson();
    Map<String, Object> jsonResponse = new HashMap<>();
    jsonResponse.put("error", errorMessage);
    jsonResponse.put("status", "UNPROCESSABLE_ENTITY");

    response.setContentType("application/json");
    response.getWriter().write(json.toJson(jsonResponse));
    response.setStatus(422);
  }
}