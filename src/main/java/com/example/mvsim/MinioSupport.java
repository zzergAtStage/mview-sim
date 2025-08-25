package com.example.mvsim;

import io.minio.*;
import io.minio.http.Method;

import java.util.Map;
import java.util.concurrent.TimeUnit;

public class MinioSupport {
  private final MinioClient client;
  private final String bucket;

  public MinioSupport(String endpoint, String accessKey, String secretKey, String bucket) {
    this.client = MinioClient.builder()
        .endpoint(endpoint)
        .credentials(accessKey, secretKey)
        .build();
    this.bucket = bucket;
  }

  public String presignGet(String objectKey, int minutes) throws Exception {
    return client.getPresignedObjectUrl(
        GetPresignedObjectUrlArgs.builder()
            .method(Method.GET)
            .bucket(bucket)
            .object(objectKey)
            .expiry((int) TimeUnit.MINUTES.toSeconds(minutes))
            .extraQueryParams((Map<String,String>) null)
            .build()
    );
  }
}
