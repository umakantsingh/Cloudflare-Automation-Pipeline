variable "zone_id" { type = string }
variable "domain" { type = string }
variable "rate_limit_threshold" { type = number; default = 100 }
variable "rate_limit_period" { type = number; default = 60 }
