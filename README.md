# Kubernetes Hello Page with Alibaba ACK + Ingress + DNS

This repo provisions and exposes a simple hello-page application on Alibaba Cloud ACK (Kubernetes) using:

- NGINX Ingress Controller (ACK add-on)
- Alibaba Cloud NLB (auto-created by ingress controller)
- Alibaba DNS (AliDNS)
- OpenTofu (or Terraform-compatible workflow)

## Architecture Overview

```text
User -> DNS (AliDNS)
	-> NLB (Ingress Controller)
	-> Ingress Rule
	-> Kubernetes Service
	-> Pod (nginx)
```

## Components

### 1. Infrastructure (OpenTofu/Terraform)

This repo creates a wildcard DNS record:

```text
*.w-<workspace_id>.<zone_domain> -> CNAME -> NLB hostname
```

Key files:

- `main.tf`: wildcard AliDNS record creation
- `variables.tf`: input variables
- `outputs.tf`: record ID and wildcard FQDN pattern output
- `env.tfvars`: environment values for apply

### 2. Kubernetes Resources

`hello-world.yaml` includes:

- Namespace
- ConfigMap (custom nginx config)
- Deployment (nginx)
- Service (ClusterIP)
- Ingress (host-based routing)

## Prerequisites

- Alibaba Cloud account
- ACK cluster already created
- NGINX Ingress Controller installed as ACK add-on
- Domain zone available in AliDNS
- Optional: DNS delegation configured for subdomain zones
- Alibaba Cloud credentials exported in shell

## Configuration

Terraform/OpenTofu variables:

| Variable | Description |
| --- | --- |
| `workspace_id` | Subdomain identifier, for example `w-alisbox01` |
| `zone_domain` | Base domain, for example `account1.dev.sparq-qd.com` |
| `nlb_hostname` | NLB DNS endpoint |
| `ttl` | DNS TTL in seconds |
| `create` | Set `false` to skip record creation |

## Deployment Steps

### 1. Get NLB Hostname

In Alibaba Cloud Console:

1. Go to Server Load Balancer.
2. Find the ingress-created NLB.
3. Copy its DNS hostname, for example:

```text
nlb-xxxx.ap-southeast-1.nlb.aliyuncsslbintl.com
```

Important: use the NLB hostname with CNAME, not an IP address.

### 2. Apply OpenTofu (or Terraform)

Update `env.tfvars` first, then run:

```bash
tofu init
tofu plan -var-file=env.tfvars -out=plan.tfplan
tofu apply plan.tfplan
```

Terraform equivalent:

```bash
terraform init
terraform plan -var-file=env.tfvars -out=plan.tfplan
terraform apply plan.tfplan
```

This creates:

```text
*.w-alisbox01.account1.dev.sparq-qd.com -> NLB
```

### 3. Deploy Application

```bash
kubectl apply -f hello-world.yaml
```

### 4. Verify Resources

```bash
kubectl get pods -n hello-world
kubectl get svc -n hello-world
kubectl get ingress -n hello-world
```

## Access Application

```text
http://hello-page.w-alisbox01.account1.dev.sparq-qd.com
```

Expected response:

```text
hello from hello-page
```

## Debugging Guide

### DNS Check

```bash
dig hello-page.<workspace_id>.<zone_domain>
```

### Ingress Check

```bash
kubectl describe ingress hello-world-ingress -n hello-world
```

### Endpoint Check

```bash
kubectl get endpoints -n hello-world
```

### Ingress Logs

```bash
kubectl logs -n ingress-nginx -l app.kubernetes.io/name=ingress-nginx
```

## Common Pitfalls

- Using IP with CNAME instead of NLB hostname
- Wrong `zone_domain` (must be base DNS zone)
- Missing DNS delegation for subdomain zones
- Ingress host mismatch with requested URL
- Missing or wrong `ingressClassName`
- Wrong container image in workload
- Invalid hostname characters (use `-`, not `_`)

## Design Notes

- Wildcard DNS reduces per-app DNS management
- Each workspace is isolated by subdomain
- Ingress enables cloud-native host-based routing


## Example

```hcl
workspace_id = "w-alisbox01"
zone_domain  = "account1.dev.sparq-qd.com"
```

Result:

```text
hello-page.w-alisbox01.account1.dev.sparq-qd.com
```

## Notes

- Local plan/state files are intentionally ignored by `.gitignore`.
- Keep sensitive values out of committed tfvars files.
