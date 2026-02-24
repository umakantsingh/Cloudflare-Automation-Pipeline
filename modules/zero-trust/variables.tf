variable "account_id" { type = string }
variable "zone_id" { type = string }
variable "domain" { type = string }
variable "environment" { type = string }
variable "tunnel_name" { type = string; default = "umakant-us-tunnel" }
variable "tunnel_secret" { type = string; sensitive = true; default = "" }
variable "admin_email" { type = string; default = "umakants.mail@gmail.com" }
