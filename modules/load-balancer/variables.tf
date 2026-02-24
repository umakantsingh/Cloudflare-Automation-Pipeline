variable "zone_id" { type = string }
variable "account_id" { type = string; default = "" }
variable "domain" { type = string }
variable "environment" { type = string }
variable "admin_email" { type = string; default = "umakants.mail@gmail.com" }
variable "primary_origin_ip" { type = string; default = "192.0.2.1" }
variable "failover_origin_ip" { type = string; default = "192.0.2.2" }
