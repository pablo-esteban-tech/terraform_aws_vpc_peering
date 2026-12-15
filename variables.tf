########################################
# CONFIGURACION GENERAL
########################################

variable "project_name" {
  type = string

  description = "Nombre del proyecto. Se apendizará al nombre de los objetos creados."
}


variable "vpc_peering_config" {
  type = object({
    auto_accept = bool
  })

  description = "Configuración general para el VPC Peering. Solo si auto_accept vale true se pueden aplicar las opciones del peering para habilitar la resolución de hostnames DNS entre las VPCs, en caso de que se quiera."
  
  default = {
    auto_accept = false
  }
}

########################################
# CONFIGURACION SOLICITANTE
########################################

variable "requester_config" {
  type = object({
    # esto representa (a muy grandes rasgos) un objeto devuelto por el recurso aws_vpc. Solo indicamos las propiedades del objeto que nos interesan
    vpc = object({
      id = string
      cidr_block = string
      enable_dns_hostnames = optional(bool, true)
    })

    allow_remote_vpc_dns_resolution = optional(bool, false)

    # si no se le da valor, es un map vacio
    route_tables_to_peer = optional(
      map(object({
        id = string
      })),
      {}
    )
  })

  description = "Configuración del solicitante. Se debe pasar, en vpc, un objeto devuelto por el recurso aws_vpc. En allow_remote_vpc_dns_resolution indicamos si queremos permitir que, una vez sea establecido el peering, la VPC receptora de la solicitud pueda resolver nombres DNS pertenecientes a esta VPC, aunque para que esta opción pueda valer true, var.vpc_peering_config.auto_accept también debe valer true."
}

########################################
# CONFIGURACION RECEPTOR
########################################

variable "peer_config" {
  type = object({
    vpc = object({
      id = string
      cidr_block = string
      enable_dns_hostnames = optional(bool, true)
    })

    allow_remote_vpc_dns_resolution = optional(bool, false)

    # si no se le da valor, es un map vacio
    route_tables_to_peer = optional(
      map(object({
        id = string
      })),
      {}
    )
  })

  description = "Configuración del receptor de la solicitud. Puede ser la misma cuenta y misma región que lo detallado en requester_config, o puede ser distinto."
}