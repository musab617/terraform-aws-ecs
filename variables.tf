variable "image_tag" {
  description = "Tag of the app image in ECR"
  type        = string
  default     = "v1"
}

variable "app_count" {
  description = "Number of running copies. Each copy has its own Redis, so keep it at 1 until Redis is moved out"
  type        = number
  default     = 1
}
