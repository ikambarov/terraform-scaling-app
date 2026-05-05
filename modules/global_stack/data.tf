data "aws_caller_identity" "this" {}

locals {
  cloudfront_cache_policy_caching_disabled_id    = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
  cloudfront_cache_policy_caching_optimized_id   = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  cloudfront_origin_request_policy_all_viewer_id = "216adef6-5c7f-47e4-b989-5492eafa07d3"
}
