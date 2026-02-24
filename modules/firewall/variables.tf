variable "zone_id" { type = string }
variable "domain" { type = string }
variable "environment" { type = string }
variable "account_id" { type = string; default = "" }
variable "blocked_countries" { type = list(string); default = [] }
variable "allowed_ips" { type = list(string); default = [] }
variable "enable_bot_management" { type = bool; default = false }
