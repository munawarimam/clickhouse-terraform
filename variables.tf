variable "clickhouse_ip" {
  description = "IP for ClickHouse server"
  type        = string
}

variable "ssh_user" {
  description = "SSH username for ClickHouse"
  type        = string
}

variable "ssh_private_key" {
  description = "Path to SSH private key"
  type        = string
}

variable "clickhouse_user" {
  description = "Username for ClickHouse user"
  type        = string
}

variable "clickhouse_pass" {
  description = "Password for ClickHouse user"
  type        = string
}

variable "clickhouse_user_read" {
  description = "Username for ClickHouse user read"
  type        = string
}

variable "clickhouse_pass_read" {
  description = "Password for ClickHouse user read"
  type        = string
}