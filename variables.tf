variable "zone_domain" {
  description = "Alibaba Cloud DNS zone, e.g. dev.sparq-qd.com"
  type        = string
}

variable "workspace_id" {
  description = "Workspace identifier used as the subdomain label, e.g. w-alisbox01"
  type        = string
}

variable "nlb_hostname" {
  description = "NLB hostname to point the wildcard CNAME at"
  type        = string
}

variable "create" {
  description = "Set to false to skip record creation (no-op apply)"
  type        = bool
  default     = true
}

variable "ttl" {
  description = "TTL in seconds"
  type        = number
  default     = 600
}
