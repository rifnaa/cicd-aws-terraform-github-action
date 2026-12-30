variable "alert_email" {
  description = "Email recipient for DynamoDB quarantine alerts"
  type        = string
  nullable    = false

  validation {
    condition = can(regex(
      "^[^@[:space:]]+@[^@[:space:]]+\\.[^@[:space:]]+$",
      var.alert_email
    ))

    error_message = "alert_email must be a valid email address."
  }
}
