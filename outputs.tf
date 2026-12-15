output "vpc_peering_connection" {
  value = {
    peering_connection = aws_vpc_peering_connection.vpc_peer_conn
    
    accepter = aws_vpc_peering_connection_accepter.vpc_peer_conn_accepter
    
    # las opciones habilitadas solo se deben mostrar si se usa auto_accept, de lo contrario, terraform sale con un error porque no se crean dichos objetos
    options = var.vpc_peering_config.auto_accept ? {
      options_requester = aws_vpc_peering_connection_options.vpc_peer_conn_options_requester[0]

      options_peer = aws_vpc_peering_connection_options.vpc_peer_conn_options_peer[0]
    } : {}
  }
}

output "requester_routes" {
  value = aws_route.requester_routes
}

output "peer_routes" {
  value = aws_route.peer_routes
}