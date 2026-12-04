variable "owner" {
  type        = string
  description = "Owner tag to which the artifacts belong"
  default     = "mpnc"
}

variable "aws_region" {
  type        = string
  description = "AWS Region for image"
  default     = "ap-southeast-1"
}
variable "aws_instance_type" {
  type        = string
  description = "Instance Type for Image"
  default     = "t2.small"
}
