########################################
# SOPORTE PARA HOSTNAMES DNS
########################################

resource "null_resource" "pre_check_requester_supports_dns_hostnames" {
  lifecycle {
    precondition {
      condition = var.requester_config.vpc.enable_dns_hostnames
      error_message = "La VPC solicitante no tiene habilitado el soporte para hostnames DNS, por tanto, la opción var.requester_config.allow_remote_vpc_dns_resolution no puede valer true."
    }
  }

  # si esta propiedad del solicitante no vale true, no se quiere habilitar DNS para esta VPC, así que no es necesario realizar esta comprobacion
  # ademas esta comprobacion es necesaria si el auto_accept vale true, porque de lo contrario no se aplican las opciones DNS
  count = (
    var.requester_config.allow_remote_vpc_dns_resolution
    && 
    var.vpc_peering_config.auto_accept
  ) ? 1 : 0
}


resource "null_resource" "pre_check_accepter_supports_dns_hostnames" {
  lifecycle {
    precondition {
      condition = var.peer_config.vpc.enable_dns_hostnames
      error_message = "La VPC receptora no tiene habilitado el soporte para hostnames DNS, por tanto, la opción var.requester_config.allow_remote_vpc_dns_resolution no puede valer true."
    }
  }
  
  # si esta propiedad del receptor no vale true, no se quiere habilitar DNS para esta VPC, así que no es necesario realizar esta comprobacion
  # ademas esta comprobacion es necesaria si el auto_accept vale true, porque de lo contrario no se aplican las opciones DNS
  count = (
    var.peer_config.allow_remote_vpc_dns_resolution 
    && 
    var.vpc_peering_config.auto_accept
  ) ? 1 : 0
}

resource "null_resource" "pre_check_dns_is_not_used_without_auto_accept" {
  lifecycle {
    precondition {
      # nos aseguramos que las propiedades enable_dns_hostnames solo valgan true cuando auto_accept está habilitado
      condition = ! (
          var.peer_config.allow_remote_vpc_dns_resolution
          ||
          var.requester_config.allow_remote_vpc_dns_resolution
        )

      error_message = "ERROR: para poder realizar configuraciones a nivel de DNS en var.requester_config y en var.peer_config es necesario que var.vpc_peering_config.auto_accept valga true. De lo contrario las opciones solicitadas no pueden ser aplicadas en este módulo automáticamente y por tanto deben valer false."
    }
  }

  # solamente debemos realizar esta comprobación cuando no hay auto_accept, cuando sí lo hay, las opciones DNS pueden valer lo que el usuario del módulo prefiera
  count = ! var.vpc_peering_config.auto_accept ? 1 : 0
}