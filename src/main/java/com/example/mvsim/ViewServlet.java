package com.example.mvsim;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.util.List;

@WebServlet(name = "view", urlPatterns = "/view")
public class ViewServlet extends ServletBase {
  @Override
  protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
    String idStr = req.getParameter("id");
    resp.setContentType("text/html; charset=UTF-8");
    if (idStr == null) { resp.getWriter().write("Missing id"); return; }

    try (Connection c = ds.getConnection()) {
      long id = Long.parseLong(idStr);
      List<String> keys = Db.pageKeys(c, id);

      StringBuilder sb = new StringBuilder("<html><head><title>View</title></head><body>");
      sb.append("<h3>Document #").append(id).append("</h3>");
      if (keys.isEmpty()) {
        sb.append("No pages.");
      } else {
        sb.append("<ol>");
        for (String key : keys) {
          String url;
          try {
            url = minio.presignGet(key, 15);
          } catch (Exception ex) {
            url = "# (presign failed: " + ex.getMessage() + ")";
          }
          // Browser may not natively render TIFF; still provide link.
          sb.append("<li><a target='_blank' href='").append(url).append("'>Page: ").append(key).append("</a></li>");
        }
        sb.append("</ol>");
      }
      sb.append("<p><a href='home'>&larr; back</a></p>");
      sb.append("</body></html>");
      resp.getWriter().write(sb.toString());
    } catch (Exception e) {
      resp.setStatus(500);
      resp.getWriter().write("Error: " + e.getMessage());
    }
  }
}
