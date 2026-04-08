terraform {
  required_providers {
    alicloud = {
      source  = "aliyun/alicloud"
      version = ">= 1.209"
    }
  }
}

resource "alicloud_alidns_record" "workspace_wildcard" {
  count = var.create ? 1 : 0

  domain_name = var.zone_domain
  rr          = "*.${var.workspace_id}"
  type        = "CNAME"
  value       = var.nlb_hostname
  ttl         = var.ttl
}
