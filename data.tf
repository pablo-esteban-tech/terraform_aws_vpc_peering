########################################
# REGIONES
########################################

data "aws_region" "requester_region" {
  provider = aws 
}

data "aws_region" "peer_region" {
  provider = aws.peer
}

########################################
# INFORMACION CUENTAS
########################################

data "aws_caller_identity" "requester_account_info" {
 provider = aws
}

data "aws_caller_identity" "peer_account_info" {
 provider = aws.peer
}