variable "location" {
  description = "Azure region (must be allowed by the Azure for Students policy)"
  type        = string
  default     = "germanywestcentral"
}

variable "project" {
  description = "Short project name used in resource names"
  type        = string
  default     = "group6"
}
