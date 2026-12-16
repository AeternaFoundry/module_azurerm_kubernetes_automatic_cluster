variable "kubernetes_automatic_clusters" {
  description = <<EOT
Map of kubernetes_automatic_clusters, attributes below
Required:
    - location
    - name
    - resource_group_name
    - identity (block):
        - identity_ids (optional)
        - type (required)
Optional:
    - tags
    - api_server_access (block):
        - authorized_ip_ranges (optional)
        - subnet_id (optional)
    - hosted_system (block):
        - node_subnet_id (required)
        - system_node_subnet_id (required)
    - private_cluster (block):
        - private_dns_zone_id (optional)
        - public_fully_qualified_domain_name_enabled (optional)
    - service_mesh (block):
        - certificate_authority (optional, block):
            - certificate_chain_object_name (required)
            - certificate_object_name (required)
            - key_object_name (required)
            - key_vault_id (required)
            - root_certificate_object_name (required)
        - external_ingress_gateway_enabled (optional)
        - internal_ingress_gateway_enabled (optional)
        - proxy_redirect_mechanism (optional)
        - revisions (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - web_app_routing_ingress (block):
        - default_nginx_controller (optional)
        - dns_zone_ids (optional)
        - istio_enabled (optional)
EOT

  type = map(object({
    location            = string
    name                = string
    resource_group_name = string
    tags                = optional(map(string))
    identity = object({
      identity_ids = optional(set(string))
      type         = string
    })
    api_server_access = optional(object({
      authorized_ip_ranges = optional(set(string))
      subnet_id            = optional(string)
    }))
    hosted_system = optional(object({
      node_subnet_id        = string
      system_node_subnet_id = string
    }))
    private_cluster = optional(object({
      private_dns_zone_id                        = optional(string)
      public_fully_qualified_domain_name_enabled = optional(bool)
    }))
    service_mesh = optional(object({
      certificate_authority = optional(object({
        certificate_chain_object_name = string
        certificate_object_name       = string
        key_object_name               = string
        key_vault_id                  = string
        root_certificate_object_name  = string
      }))
      external_ingress_gateway_enabled = optional(bool)
      internal_ingress_gateway_enabled = optional(bool)
      proxy_redirect_mechanism         = optional(string)
      revisions                        = list(string)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    web_app_routing_ingress = optional(object({
      default_nginx_controller = optional(string)
      dns_zone_ids             = optional(list(string))
      istio_enabled            = optional(bool)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        can(regex("^[a-zA-Z0-9]$|^[a-zA-Z0-9][-_a-zA-Z0-9]{0,61}[a-zA-Z0-9]$", v.name))
      )
    ])
    error_message = "name must start and end with a letter or number, and can only contain letters, numbers, hyphens, and underscores, and be between 1 and 63 characters in length"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        contains(["UserAssigned", "SystemAssigned"], v.identity.type)
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.api_server_access == null || (v.api_server_access.authorized_ip_ranges == null || (alltrue([for x in v.api_server_access.authorized_ip_ranges : can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|3[0-2]))?$", x))])))
      )
    ])
    error_message = "must start with IPV4 address and/or slash, number of bits (0-32) as prefix. Example: 127.0.0.1/8"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.api_server_access == null || (v.api_server_access.subnet_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.api_server_access.subnet_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.hosted_system == null || (can(regex("^(/[^/]+/[^/]+)+$", v.hosted_system.node_subnet_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.hosted_system == null || (can(regex("^(/[^/]+/[^/]+)+$", v.hosted_system.system_node_subnet_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.private_cluster == null || (v.private_cluster.private_dns_zone_id == null || ((can(regex("^(/[^/]+/[^/]+)+$", v.private_cluster.private_dns_zone_id))) || (contains(["System", "None"], v.private_cluster.private_dns_zone_id))))
      )
    ])
    error_message = "any of: must be a valid Azure resource ID; must be one of: \"System\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.service_mesh == null || (v.service_mesh.proxy_redirect_mechanism == null || (contains(["CNIChaining", "InitContainers"], v.service_mesh.proxy_redirect_mechanism)))
      )
    ])
    error_message = "must be one of: \"CNIChaining\", \"InitContainers\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.service_mesh == null || (v.service_mesh.certificate_authority == null || (length(v.service_mesh.certificate_authority.root_certificate_object_name) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.service_mesh == null || (v.service_mesh.certificate_authority == null || (length(v.service_mesh.certificate_authority.certificate_chain_object_name) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.service_mesh == null || (v.service_mesh.certificate_authority == null || (length(v.service_mesh.certificate_authority.certificate_object_name) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.service_mesh == null || (v.service_mesh.certificate_authority == null || (length(v.service_mesh.certificate_authority.key_object_name) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.service_mesh == null || (alltrue([for x in v.service_mesh.revisions : anytrue([for p in ["asm-"] : startswith(x, p)])]))
      )
    ])
    error_message = "must start with one of the allowed prefixes"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.web_app_routing_ingress == null || (v.web_app_routing_ingress.dns_zone_ids == null || (alltrue([for x in v.web_app_routing_ingress.dns_zone_ids : (can(regex("^(/[^/]+/[^/]+)+$", x))) || (can(regex("^(/[^/]+/[^/]+)+$", x)))])))
      )
    ])
    error_message = "any of: must be a valid Azure resource ID; must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.web_app_routing_ingress == null || (v.web_app_routing_ingress.default_nginx_controller == null || (contains(["AnnotationControlled", "Internal", "External"], v.web_app_routing_ingress.default_nginx_controller)))
      )
    ])
    error_message = "must be one of: \"AnnotationControlled\", \"Internal\", \"External\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_automatic_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

