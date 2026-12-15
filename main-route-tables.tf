########################################
# REQUESTER ROUTE TABLES
########################################

# rutas que son añadidas a las tablas de rutas del solicitante que sean pasadas al llamar a este modulo
# la ruta permite la comunicacion con el rango IP de la VPC remota a través del VPC peering
resource "aws_route" "requester_routes" {
  provider = aws.requester

  for_each = var.requester_config.route_tables_to_peer

  route_table_id = each.value.id

  # el destino es el rango IP de la VPC del peer
  destination_cidr_block = var.peer_config.vpc.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peer_conn.id
}


########################################
# PEER ROUTE TABLES
########################################

# rutas que son añadidas a las tablas de rutas del receptor que sean pasadas al llamar a este modulo
# la ruta permite la comunicacion con el rango IP de la VPC remota a través del VPC peering
resource "aws_route" "peer_routes" {
  provider = aws.peer 

  for_each = var.peer_config.route_tables_to_peer

  route_table_id = each.value.id

  # el destino es el rango IP de la VPC del solicitante
  destination_cidr_block = var.requester_config.vpc.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peer_conn.id
}