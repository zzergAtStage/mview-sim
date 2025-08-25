package com.example.mvsim;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.util.List;

@WebServlet(name = "home", urlPatterns = "/home")
public class HomeServlet extends ServletBase {
  @Override
  protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
    resp.setContentType("text/html; charset=UTF-8");
    try (Connection c = ds.getConnection()) {
      List<Db.Doc> docs = Db.listDocs(c);
      StringBuilder sb = new StringBuilder();
      sb.append("<html><head><title>Docs</title></head><body>");
      sb.append("<h3>Documents</h3><table border='1' cellpadding='5'>");
      sb.append("<tr><th>ID</th><th>Invoice</th><th>Supplier</th><th>Status</th><th>Pages</th><th>Created</th><th>View</th></tr>");
      for (Db.Doc d : docs) {
        sb.append("<tr>")
          .append("<td>").append(d.id).append("</td>")
          .append("<td>").append(d.invoiceNo).append("</td>")
          .append("<td>").append(d.supplier).append("</td>")
          .append("<td>").append(d.status).append("</td>")
          .append("<td>").append(d.pageCount).append("</td>")
          .append("<td>").append(d.createdAt).append("</td>")
          .append("<td><a href='view?id=").append(d.id).append("'>open</a></td>")
          .append("</tr>");
      }
      sb.append("</table></body></html>");
      resp.getWriter().write(sb.toString());
    } catch (Exception e) {
      resp.setStatus(500);
      resp.getWriter().write("Error: " + e.getMessage());
    }
  }
}
