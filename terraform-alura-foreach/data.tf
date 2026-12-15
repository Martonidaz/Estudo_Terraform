# Data source apenas LÊ os buckets criados pelo resource acima
data "aws_s3_bucket" "existentes" {
  for_each = aws_s3_bucket.buckets
  bucket   = each.value.bucket
}
