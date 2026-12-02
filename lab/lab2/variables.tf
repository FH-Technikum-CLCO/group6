variable "location" {
  description = "Azure region where resources will be deployed (must be allowed by the subscription policy)"
  type        = string
  default     = "germanywestcentral"
}

variable "project" {
  description = "Short project name, used in resource names (lowercase letters and numbers only)"
  type        = string
  default     = "group6"
}
