variable "db_password" {
  type        = string
  description = "Database ka login password"
  sensitive   = true       # Isse password terminal par print nahi hoga 
}

variable "enable_monitoring" {
  type        = bool
  default     = false
  description = "Count wala jugad: Prod mein monitoring container chahiye ya nahi"
}