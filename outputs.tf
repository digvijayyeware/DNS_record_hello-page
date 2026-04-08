output "record_id" {
  description = "Alibaba Cloud DNS record ID"
  value       = var.create ? alicloud_alidns_record.workspace_wildcard[0].id : null
}

output "fqdn_pattern" {
  description = "Wildcard pattern that resolves to the NLB"
  value       = "*.${var.workspace_id}.${var.zone_domain}"
}
