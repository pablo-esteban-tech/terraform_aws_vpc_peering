# AWS VPC Peering - Terraform Module

## Contents

* [Introduccion](#introduccion)
* [Variables de Entrada](#variables)
* [Valores de Salida](#ouputs)
* [Limitaciones](#limitaciones)
* [Ejemplos de Uso](#ejemplos-de-uso)

## Introduccion

Este módulo de Terraform se utiliza para establecer VPC peering entre dos VPCs.

Las VPCs pueden estar en distintas regiones e incluso pertenecer a distintas cuentas. Toda la información en ese aspecto debe provenir de los providers.

Se crean los siguientes recursos:

* **VPC Peering Connection** entre las dos VPCs que se desee.
* **VPC Peering Connection Accepter** (opcionalmente): solo en caso de que se quiera la aceptación automática.
* **VPC Peering Connection Options** (opcionalmente): solo en caso de que esté activada la aceptcación automática, se puede configurar si se permite la resolución de nombres DNS de manera cruzada entre las VPCs. 
* **Rutas** (opcionalmente): podemos pasar al módulo las tablas de rutas que queramos modificar para añadir una ruta y permitir la comunicación entre las VPCs.

## Variables de Entrada

* [Variables Generales](#variables-generales)
* [Variables para Solicitante (Requester)](#variables-requester)
* [Variables para Receptor (Peer)](#variables-peer)
* [Providers](#providers)

### Variables Generales

Las variables generales son las siguientes:

* **project_name**: (requerida) El nombre del proyecto. Esta variable se apendiza en los recursos creados, y se incluye en las etiquetas de los recursos.

* **vpc_peering_config**: (opcional) Configuración general para el VPC Peering. Se trata de un objeto, actualmente con una sola opción, **auto_accept**. Solo si dicha propedad vale true se pueden aplicar las opciones del peering para habilitar la resolución de hostnames DNS entre las VPCs, en caso de que se quiera. 
  ```hcl
  vpc_peering_config = {
    auto_accept = true
  }
  ```

### Variables para Solicitante (Requester)

La variable para la configuración general del solicitante de la conexión es **requester_config**, que tiene las siguientes propiedades:

* **vpc**: se debe pasar un objeto devuelto por el recurso aws_vpc, o por lo menos las propiedades id, cidr_block, y enable_dns_hostnames.
* **allow_remote_vpc_dns_resolution**: indicamos si queremos permitir que, una vez sea establecido el peering, la VPC receptora de la solicitud pueda resolver nombres DNS pertenecientes a esta VPC, aunque para que esta opción pueda valer true, **vpc_peering_config.auto_accept** también debe valer true, y la propia VPC tiene que permitir la resolución de hostames DNS.
* **route_tables_to_peer**: opcionalmente podemos pasar al módulo los objetos de tablas de rutas de la VPC solicitante a las que queramos añadir una ruta que permita la comunicación entre las VPCs. Debe proporcionarse un map de objetos, como mínimo con la estructura que se indica en el siguiente ejemplo. Nuestro módulo **create_vpc**, en su output **route_tables** proporciona la salida en el formato que este módulo espera.

Ejemplo de uso:

```hcl
requester_config = {
  vpc = aws_vpc.vpc1
  allow_remote_vpc_dns_resolution = false
  route_tables_to_peer = {
    route_table1 = {
      id = <route_table1_id>
    }
    route_table2 = {
      id = <route_table2_id>
    }
  }
}
```

### Variables para Receptor (Peer)

La variable para la configuración general del receptor de la solicitud de conexión es **peer_config**, que tiene las siguientes propiedades:

* **vpc**: se debe pasar un objeto devuelto por el recurso aws_vpc, o por lo menos las propiedades id, cidr_block, y enable_dns_hostnames.
* **allow_remote_vpc_dns_resolution**: indicamos si queremos permitir que, una vez sea establecido el peering, la VPC solicitante de la solicitud pueda resolver nombres DNS pertenecientes a esta VPC, aunque para que esta opción pueda valer true, **vpc_peering_config.auto_accept** también debe valer true, y la propia VPC tiene que permitir la resolución de hostames DNS.
* **route_tables_to_peer**: opcionalmente podemos pasar al módulo los objetos de tablas de rutas de la VPC receptora a las que queramos añadir una ruta que permita la comunicación entre las VPCs. Debe proporcionarse un map de objetos, como mínimo con la estructura que se indica en el siguiente ejemplo. Nuestro módulo **create_vpc**, en su output **route_tables** proporciona la salida en el formato que este módulo espera.

Ejemplo de uso:

```hcl
peer_config = {
  vpc = aws_vpc.vpc2
  allow_remote_vpc_dns_resolution = true
  route_tables_to_peer = {
    route_table1 = {
      id = <route_table1_id>
    }
    route_table2 = {
      id = <route_table2_id>
    }
  }
}
```

### Providers

Aunque no se trata necesariamente de un valor de entrada, es necesario entender que este módulo utiliza un proveedor distinto para el solicitante y el receptor de la solicitud de Peering. De esta manera las VPCs pueden estar en distintas regiones e incluso pertenecer a distintas cuentas.

El módulo, al ser llamado, espera que se le declaren los siguientes proveedores:

* **aws.requester**: el provider con la información relativa al solicitante de la conexión, que debe incluir información tanto sobre la región como sobre una cuenta con permisos sobre dicha VPC.
* **aws.peer**: el provider con la información relativa al receptor de la conexión, que debe incluir información tanto sobre la región como sobre una cuenta con permisos sobre dicha VPC.

Más información en [Ejemplos de Uso](#ejemplos-de-uso)

## Valores de Salida

Los valores de salida son los siguientes:

* [vpc_peering_connection](#vpc_peering_connection)
* [requester_routes](#requester_routes)
* [peer_routes](#peer_routes)

### vpc_peering_connection 

Devuelve un objeto con las siguientes propiedades:

* **peering_connection**: el objeto devuelto por el recurso **aws_vpc_peering_connection**.
* **accepter**: el objeto devuelto por el recurso **aws_vpc_peering_connection_accepter**. Se devuelve tanto si hay aceptación automática como si no.
* **options**: si no hay aceptación automática devuelve un map vacío {}, si la hubiera, entrega un map con lo siguiente:
  * **options_requester**: el objeto creado por el recurso aws_vpc_peering_connection_options para el solicitante.
  * **options_peer**: el objeto creado por el recurso aws_vpc_peering_connection_options para el receptor de la solicitud.

### requester_routes 

Devuelve los objetos que representan a las rutas creadas para las tablas de rutas del solicitante. Si no se han querido crear, se entrega un map vacío {}.

### peer_routes

Devuelve los objetos que representan a las rutas creadas para las tablas de rutas del repector de la solicitud. Si no se han querido crear, se entrega un map vacío {}.

## Limitaciones

Antes de utilizar este módulo es necesario tener en cuenta las siguientes limitaciones:

* [Opciones DNS Requieren Autoaceptación](#opciones-dns-requieren-autoaceptacion)

### Opciones DNS Requieren Autoaceptación

Se intentó implementar la posibilidad de desplegar las opciones del peering relativas al DNS en base a si la aceptación del peering se había producido o no, en lugar a en base de si se había activado en **auto_accept**.

Para ello, los recursos **aws_vpc_peering_connection_options** utilizaban **count** y consultaban el valor de **aws_vpc_peering_connection.vpc_peer_conn.accept_status**. De la siguiente manera:

```hcl
resource "aws_vpc_peering_connection_options" "vpc_peer_conn_options_requester" {
    provider = aws.requester 
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peer_conn.id 
    requester {
        allow_remote_vpc_dns_resolution = var.requester_config.allow_remote_vpc_dns_resolution
    }

    ...

    count = (
      aws_vpc_peering_connection.vpc_peer_conn.accept_status == "active" 
      ?
        1
      :
        0
    )
}
```

Este funcionamiento nos daría una gran flexibilidad, posibilidando que **auto_accept** pueda valer false, que la conexión sea aceptada, por ejemplo de manera interactiva, y que la siguiente vez que se ejecute este módulo, las opciones del peering sean aplicadas.

Sin embargo, como el valor de **aws_vpc_peering_connection.vpc_peer_conn.accept_status** solamente se conoce tras el apply, y no durante el plan, la creación de este recurso no puede ser controlada por esta consulta.

Por tanto, hemos tenido que obligar a que, si se quieren utilizar las opciones DNS del módulo, **auto_accept** debe valer true.

```hcl
resource "aws_vpc_peering_connection_options" "vpc_peer_conn_options_requester" {
  ...

  count = var.vpc_peering_config.auto_accept ? 1 : 0
}
```

## Ejemplos de Uso

Un ejemplo sencillo donde las dos VPCs están en la misma región y cuenta, y por tanto se utiliza el mismo provider para el solicitante y el receptor:

```hcl
provider "aws" {
    region = "eu-north-1"
    
    access_key = ...
    secret_key = ...
}

module "vpc_peering" {
  source = ...

  providers = {
    aws.requester = aws
    aws.peer = aws
  }

  project_name = "project1"

  vpc_peering_config = {
    auto_accept = true
  }

  requester_config = {
    vpc = aws_vpc.vpc_requester
    allow_remote_vpc_dns_resolution = true

    route_tables_to_peer = {
      default_route_table = aws_default_route_table.default_route_table_requester
    }
  }

  requester_config = {
    vpc = aws_vpc.vpc_peer
    allow_remote_vpc_dns_resolution = true

    route_tables_to_peer = {
      default_route_table = aws_default_route_table.default_route_table_peer
    }
  }
}
```

Otro ejemplo, en este caso las VPCs pertenecen a distintas cuentas y están en distintas regiones, solo incluiremos la información necesaria en este ejemplo que sea distinta al caso anterior:

```hcl
provider "aws" {
    alias = "cuenta1"
    region = "eu-north-1"
    
    access_key = ...
    secret_key = ...
}

provider "aws" {
    alias = "cuenta2"
    region = "eu-east-1"
    
    access_key = ...
    secret_key = ...
}

module "vpc_peering" {
  source = ...

  providers = {
    aws.requester = aws.cuenta1
    aws.peer = aws.cuenta2
  }

  project_name = "project1"

  ...
}
```

