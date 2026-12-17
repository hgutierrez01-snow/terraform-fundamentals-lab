# Declaración de variables

variable project_name {
  type        = string
  description = "Name of the project"
}

variable environment {
  type        = string
  description = "Deployment environment"
}

variable replicas {
  type        = number
  description = "Number of replicas"
}

variable enable_logging {
  type        = bool
  description = "Enable or disable logging"
}

variable region {
  type        = string
  description = "Deployment region"
}

variable tags {
  type        = map(string)
  description = "Metadata associated with the project"
}