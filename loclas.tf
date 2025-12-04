locals {
  unique_suffix = substr(data.azurerm_client_config.current.subscription_id, 0, 8) # uuid częściowy
  project_name  = var.project

  tags = merge(
    var.default_tags,
    {
      project = var.project
    }
  )

  // Konfiguracja VMSS
  vmss_name = var.vmss_name

  // Konfiguracja Load Balancer (Listing 10.3)
  lb_name              = "${local.project_name}-lb"
  lb_backend_pool_name = "${local.project_name}-lb-backend"
  lb_probe_name        = "${local.project_name}-lb-probe"
  lb_rule_name         = "${local.project_name}-lb-rule"

  // Konfiguracja autoscaling (Listing 10.3)
  autoscale_name = "${local.project_name}-autoscale"
  lb_diagnostic_name = "${local.project_name}-lb-diag" // Wprowadzone dla monitoringu
}