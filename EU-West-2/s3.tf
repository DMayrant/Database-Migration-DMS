resource "aws_s3_bucket" "sct" {
  bucket = "dms-schema-conversion-739786453678-eu-west-2"

  tags = {
    Name = "dms-schema-conversion"
  }
}

resource "aws_s3_bucket_versioning" "sct" {
  bucket = aws_s3_bucket.sct.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "sct" {
  bucket = aws_s3_bucket.sct.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "sct" {
  bucket = aws_s3_bucket.sct.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}