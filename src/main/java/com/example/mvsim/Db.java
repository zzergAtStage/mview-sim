package com.example.mvsim;

import java.sql.*;
import java.util.*;

public final class Db {
  public static class Doc {
    public long id;
    public String invoiceNo;
    public String supplier;
    public String status;
    public int pageCount;
    public String bucket;
    public String prefix;
    public Timestamp createdAt;
  }

  public static List<Doc> listDocs(Connection c) throws SQLException {
    String sql = "select id, invoice_no, supplier, status, nvl(page_count,0), s3_bucket, s3_prefix, created_at from mv_docs order by id desc";
    try (PreparedStatement ps = c.prepareStatement(sql);
         ResultSet rs = ps.executeQuery()) {
      List<Doc> out = new ArrayList<>();
      while (rs.next()) {
        Doc d = new Doc();
        d.id        = rs.getLong(1);
        d.invoiceNo = rs.getString(2);
        d.supplier  = rs.getString(3);
        d.status    = rs.getString(4);
        d.pageCount = rs.getInt(5);
        d.bucket    = rs.getString(6);
        d.prefix    = rs.getString(7);
        d.createdAt = rs.getTimestamp(8);
        out.add(d);
      }
      return out;
    }
  }

  public static List<String> pageKeys(Connection c, long docId) throws SQLException {
    List<String> keys = new ArrayList<>();
    String sql = "select s3_key from mv_doc_pages where doc_id = ? order by page_no";
    try (PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setLong(1, docId);
      try (ResultSet rs = ps.executeQuery()) {
        while (rs.next()) keys.add(rs.getString(1));
      }
    }
    return keys;
  }
}
