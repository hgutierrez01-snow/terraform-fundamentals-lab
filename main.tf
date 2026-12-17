# Declaracion de resources

# Generacion del identificador aleatorio

resource random_pet identifier {
  length    = 2
  separator = "-"
}

# Generacion del archivo de configuracion

resource local_file configuration {
  filename = "generated/${var.project_name}-${var.environment}-${random_pet.identifier.id}.txt"

  content = <<-EOT
    APPLICATION CONFIGURATION

    Project: ${var.project_name}
    Environment: ${var.environment}
    Identifier: ${random_pet.identifier.id}
    Region: ${var.region}
    Replicas: ${var.replicas}
    Logging: ${var.enable_logging}

    TAGS
    Owner: ${var.tags["owner"]}
    Department: ${var.tags["department"]}
    Managed By: ${var.tags["managed_by"]}

    COMPANY POLICIES
    ${data.local_file.company_policy.content}
  EOT
}


# Generación del archivo de confirmación del deployment

resource local_file deployment_ready {
  filename = "generated/deployment-ready.txt"

  content = <<-EOT
    Deployment completed successfully.
    Managed by Terraform.
  EOT

  # Explicit Dependency
  depends_on = [local_file.configuration]

  # Lifecycle Protection
  lifecycle {
    prevent_destroy = true
  }
}