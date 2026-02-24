variable "zone_id" {
  type = string
}
variable "domain" {
  type = string
}
variable "ssl_mode" {
  type    = string
  default = "strict"
}
variable "min_tls_version" {
  type    = string
  default = "1.2"
}
variable "create_origin_cert" {
  type    = bool
  default = false
}
variable "enable_authenticated_origin_pulls" {
  type    = bool
  default = false
}
