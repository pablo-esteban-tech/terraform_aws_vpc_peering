########################################
# PEERING CONNECTION
########################################

resource "aws_vpc_peering_connection" "vpc_peer_conn" {
  depends_on = [ 
    null_resource.pre_check_accepter_supports_dns_hostnames,
    null_resource.pre_check_requester_supports_dns_hostnames,
    null_resource.pre_check_dns_is_not_used_without_auto_accept
  ]

  provider = aws.requester

  vpc_id = var.requester_config.vpc.id
  
  peer_vpc_id = var.peer_config.vpc.id

  # obtenemos la informacion relativa a la region y la cuenta del peer del provider aws.peer, a traves de data sources
  peer_region = data.aws_region.peer_region.id
  peer_owner_id = data.aws_caller_identity.peer_account_info.account_id

  tags = {
    Name = "vpc_peer_conn_${var.project_name}"
    side = "requester"
    requester_vpc_id = var.requester_config.vpc.id
    peer_vpc_id = var.peer_config.vpc.id
    created_on = time_static.vpc_peering_creation.rfc3339
  }
}

########################################
# PEERING CONNECTION ACCEPTER
########################################

# al poder estar en distinta region y cuenta las VPCs, tenemos que crear un objeto accepter desacoplado de aws_vpc_peering_connection.peering_connection
resource "aws_vpc_peering_connection_accepter" "vpc_peer_conn_accepter" {
  depends_on = [ 
    aws_vpc_peering_connection.vpc_peer_conn
  ]

  # los detalles de la cuenta, la región y demás información deben venir en el provider que se le pasa 
  provider = aws.peer

  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peer_conn.id 

  auto_accept = var.vpc_peering_config.auto_accept

  tags = {
    Name = "vpc_peer_conn_accepter_${var.project_name}"
    side = "accepter"
    requester_vpc_id = var.requester_config.vpc.id
    peer_vpc_id = var.peer_config.vpc.id
  }
}

########################################
# PEERING CONNECTION OPTIONS
########################################

# las opciones del solicitante
# accept status puede valer "active" o "pending-acceptance"
resource "aws_vpc_peering_connection_options" "vpc_peer_conn_options_requester" {
  # como las opciones se definen tras haberse establecido el peering, este recurso debe depender del accepter
  depends_on = [ 
    aws_vpc_peering_connection_accepter.vpc_peer_conn_accepter
  ]

  # se indica que estas opciones aplican al peering en el lado del solicitante
  provider = aws.requester 

  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peer_conn.id 

  requester {
    allow_remote_vpc_dns_resolution = var.requester_config.allow_remote_vpc_dns_resolution
  }

  # la creacion de este recurso es condicional, si no hay aceptacion automatica no se crea
  # tambien seria posible añadir esta condicion:
  # aws_vpc_peering_connection.vpc_peer_conn.accept_status == "active"
  # sin embargo cono ese valor no se conoce durante el plan, sino en el apply, no se puede utilizar en este mismo modulo
  count = var.vpc_peering_config.auto_accept ? 1 : 0
}


# las opciones del receptor
resource "aws_vpc_peering_connection_options" "vpc_peer_conn_options_peer" {
  # como las opciones se definen tras haberse establecido el peering, este recurso debe depender del accepter
  depends_on = [ 
    aws_vpc_peering_connection_accepter.vpc_peer_conn_accepter
  ]

  # se indica que estas opciones aplican al peering en el lado del solicitante
  provider = aws.peer 

  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peer_conn.id 

  accepter {
    allow_remote_vpc_dns_resolution = var.peer_config.allow_remote_vpc_dns_resolution
  }

  # la creacion de este recurso es condicional, si no hay aceptacion automatica no se crea
  # tambien seria posible añadir esta condicion:
  # aws_vpc_peering_connection.vpc_peer_conn.accept_status == "active"
  # sin embargo cono ese valor no se conoce durante el plan, sino en el apply, no se puede utilizar en este mismo modulo
  count = var.vpc_peering_config.auto_accept ? 1 : 0
}