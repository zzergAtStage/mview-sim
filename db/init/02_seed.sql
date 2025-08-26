WHENEVER SQLERROR EXIT SQL.SQLCODE
INSERT INTO mv_docs (invoice_no, supplier, status, page_count, s3_bucket, s3_prefix)
VALUES ('INV-0001','ACME Ltd','NEW',2,'invoices','inv-0001/');

INSERT INTO mv_doc_pages (doc_id, page_no, s3_key)
SELECT id, 1, 'inv-0001/page-1.tif' FROM mv_docs WHERE invoice_no='INV-0001';
INSERT INTO mv_doc_pages (doc_id, page_no, s3_key)
SELECT id, 2, 'inv-0001/page-2.tif' FROM mv_docs WHERE invoice_no='INV-0001';

COMMIT;
