package com.example.mvsim;

import javax.naming.InitialContext;
import javax.naming.NamingException;
import javax.servlet.ServletConfig;
import javax.servlet.http.HttpServlet;
import javax.sql.DataSource;

public abstract class ServletBase extends HttpServlet {
  protected DataSource ds;
  protected MinioSupport minio;

  @Override
  public void init(ServletConfig config) {
    try {
      InitialContext ic = new InitialContext();
      ds = (DataSource) ic.lookup("java:jboss/datasources/OracleDS");

      String ep  = config.getServletContext().getInitParameter("minio.endpoint");
      String ak  = config.getServletContext().getInitParameter("minio.accessKey");
      String sk  = config.getServletContext().getInitParameter("minio.secretKey");
      String bkt = config.getServletContext().getInitParameter("minio.bucket");
      minio = new MinioSupport(ep, ak, sk, bkt);
    } catch (NamingException e) {
      throw new RuntimeException("JNDI lookup failed", e);
    }
  }
}
