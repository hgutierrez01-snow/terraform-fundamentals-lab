## REQ-01 — Provider Configuration

**Estado:** ✅ Completado

### Objetivo

Configurar los providers Local y Random, estableciendo sus restricciones
de versiones y la versión mínima de Terraform.

### Providers utilizados

Un Provider es un plugin que permite a Terraform interactuar con
una plataforma, servicio o funcionalidad específica.

| Provider | Propósito | Ejemplos de recursos |
|---|---|---|
| Local | Administrar archivos en el sistema de archivos local. | `local_file`, `local_sensitive_file` |
| Random | Generar valores aleatorios administrados por Terraform. | `random_string`, `random_integer`, `random_password`, `random_pet` |

#### Local Provider

Permite crear y administrar archivos en la máquina donde
se ejecuta Terraform.

```hcl
resource local_file example {
  filename = "generated/example.txt"
  content  = "Hello Terraform!"
}
```

**Resultado:** crea un archivo llamado `example.txt` con el contenido
especificado.

#### Random Provider

Permite generar valores aleatorios que pueden ser utilizados
por otros recursos de Terraform.

```hcl
resource random_integer example {
  min = 100
  max = 999
}
```

**Resultado:** genera un número aleatorio entre 100 y 999.

El valor generado se conserva en el Terraform State mientras
el recurso no sea reemplazado.

#### ¿Cómo trabajan juntos?

Ambos providers pueden complementarse utilizando referencias:

```hcl
resource random_integer example {
  min = 100
  max = 999
}

resource local_file example {
  filename = "generated/file-${random_integer.example.result}.txt"
  content  = "Hello Terraform!"
}
```

**Flujo de ejecución:**

```text
Random Provider
      │
      ▼
Genera un número (ej. 527)
      │
      ▼
Local Provider
      │
      ▼
Crea generated/file-527.txt
```

Este ejemplo también demuestra una dependencia implícita
entre dos recursos.

### Implementación — `providers.tf`

```hcl
terraform {

  required_version = ">= 1.5.0"

  required_providers {

    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }

  }
}
```

### Conceptos aplicados

| Concepto | Descripción |
|---|---|
| `required_version` | Establece la versión compatible de Terraform CLI. |
| `required_providers` | Declara los providers necesarios para el proyecto. |
| `source` | Identifica el origen del provider. |
| `version` | Define las versiones permitidas del provider. |

#### Version Constraints

La diferencia entre `>=` y `~>` es el límite de versiones permitidas.

| Constraint | Versiones permitidas |
|---|---|
| `>= 1.5.0` | 1.5.0 en adelante |
| `~> 2.0` | >= 2.0.0 y < 3.0.0 |
| `~> 3.0` | >= 3.0.0 y < 4.0.0 |

El operador `~>` permite actualizaciones menores y parches,
evitando saltos automáticos a una nueva versión mayor.

### Inicialización y validación

Se ejecutaron los siguientes comandos desde el directorio raíz:

```powershell
terraform init
terraform validate
```

- `terraform init`: descarga e instala los providers requeridos.
- `terraform validate`: comprueba la sintaxis y consistencia de la configuración.

**Resultados obtenidos:**

| Provider | Versión instalada |
|---|---|
| Local | 2.9.1 |
| Random | 3.9.1 |

```text
Terraform has been successfully initialized!
Success! The configuration is valid.
```

### Archivos generados

| Archivo o directorio | Propósito |
|---|---|
| `.terraform/` | Almacena los providers descargados. |
| `.terraform.lock.hcl` | Registra las versiones exactas seleccionadas y sus hashes. |

> El archivo `.terraform.lock.hcl` debe incluirse en Git,
> mientras que el directorio `.terraform/` debe excluirse.

### Lecciones aprendidas

- Local administra archivos y Random genera valores aleatorios.
- Diferentes providers pueden trabajar juntos mediante referencias.
- Cada provider debe tener su correspondiente `source`.
- Terraform CLI y los providers tienen versiones independientes.
- El operador `~>` permite controlar las actualizaciones de los providers.
- El Lock File permite mantener una selección de versiones reproducible.

### Documentación oficial

- [Local Provider](https://registry.terraform.io/providers/hashicorp/local/latest/docs)
- [Random Provider](https://registry.terraform.io/providers/hashicorp/random/latest/docs)
- [Provider Requirements](https://developer.hashicorp.com/terraform/language/providers/requirements)
- [Version Constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints)
- [Dependency Lock File](https://developer.hashicorp.com/terraform/language/files/dependency-lock)

---

======================================================================================================================================================================================================

## REQ-02 — Input Variables

**Estado:** ✅ Completado

### Objetivo

Declarar variables de entrada para parametrizar la configuración
del proyecto, evitar el hardcoding y facilitar su reutilización
en diferentes entornos.

### Implementación — `variables.tf`

```hcl
# Declaración de variables

variable project_name {
  type        = string
  description = "Name of the project"
}

variable environment {
  type        = string
  description = "Deployment environment"
}

variable replicas {
  type        = number
  description = "Number of replicas"
}

variable enable_logging {
  type        = bool
  description = "Enable or disable logging"
}

variable region {
  type        = string
  description = "Deployment region"
}

variable tags {
  type        = map(string)
  description = "Metadata associated with the project"
}
```

### Implementación — `terraform.tfvars`

```hcl
# Project configuration

project_name   = "askit"
environment    = "dev"
replicas       = 2
enable_logging = true
region         = "northamerica-northeast1"

tags = {
  owner      = "platform-team"
  department = "IT"
  managed_by = "terraform"
}
```

### Conceptos aplicados

#### Argumentos de una variable

| Argumento | Descripción |
|---|---|
| `type` | Define el tipo de dato permitido. |
| `description` | Documenta el propósito de la variable. |
| `default` | Establece un valor de respaldo opcional. |

En este requerimiento se omitió `default` para que los valores
se proporcionen mediante `terraform.tfvars`.

Una variable sin `default` requiere que su valor sea
proporcionado externamente.

#### Tipos de datos

| Tipo | Descripción | Ejemplo |
|---|---|---|
| `string` | Cadena de texto | `"askit"` |
| `number` | Valor numérico | `2` |
| `bool` | Valor booleano | `true` |
| `map(string)` | Colección de pares clave-valor con valores de tipo string | `{ owner = "platform-team" }` |

Los tipos `string`, `number` y `bool` son tipos primitivos,
mientras que `map(string)` es un tipo de colección.

### Diferencia entre variables.tf y terraform.tfvars

| Archivo | Responsabilidad |
|---|---|
| `variables.tf` | Declara las variables, tipos y descripciones. |
| `terraform.tfvars` | Asigna los valores de las variables. |
| `main.tf` | Consume las variables dentro de los recursos. |

```text
variables.tf          terraform.tfvars
(Declaración)         (Asignación)
       │                     │
       └──────────┬──────────┘
                  │
                  ▼
               main.tf
           (Referencias var.*)
```

Esta separación permite modificar los valores de entrada sin
reescribir la configuración de los recursos.

### Referencias a variables

Para acceder al valor de una variable se utiliza la sintaxis:

```hcl
var.nombre_de_variable
```

Ejemplos:

```hcl
var.project_name
var.environment
var.replicas
var.enable_logging
var.region
var.tags
```

Para acceder a un elemento específico de un map:

```hcl
var.tags["owner"]
```

Resultado:

```text
"platform-team"
```

### Evitar Hardcoding

El hardcoding consiste en colocar valores configurables
directamente dentro de los recursos.

**Incorrecto:**

```hcl
resource local_file example {
  filename = "generated/askit-dev.txt"
  content  = "Project: askit"
}
```

**Correcto:**

```hcl
resource local_file example {
  filename = "generated/${var.project_name}-${var.environment}.txt"
  content  = "Project: ${var.project_name}"
}
```

La sintaxis `${}` permite insertar el valor de una expresión
dentro de una cadena de texto. Esto se conoce como String
Interpolation.

Si cambiamos `environment` de `dev` a `prod` en `terraform.tfvars`,
el nombre del archivo cambiará dinámicamente durante una
ejecución posterior de Terraform.

> Los recursos anteriores son ejemplos didácticos.

### Ejecución y validación

Las variables no se ejecutan de forma independiente.
Terraform evalúa sus valores cuando procesa la configuración.

El archivo `terraform.tfvars` se carga automáticamente
desde el directorio raíz del proyecto durante operaciones
como `terraform plan` y `terraform apply`.

#### 1. Terraform Validate

Comprueba la sintaxis y consistencia de la configuración.

```powershell
terraform validate
```

Resultado obtenido:

```text
Success! The configuration is valid.
```

#### 2. Terraform Console

Permite evaluar expresiones, consultar variables y probar
funciones de Terraform sin aplicar cambios en la infraestructura.

```powershell
terraform console
```

Una vez dentro de la consola interactiva (`>`), podemos
consultar las variables individualmente.

```hcl
var.project_name
```

Resultado:

```text
"askit"
```

También podemos consultar todas las variables construyendo
un objeto mediante la siguiente expresión:

```hcl
{ project = var.project_name, environment = var.environment, replicas = var.replicas, logging = var.enable_logging, region = var.region, tags = var.tags }
```

Resultado obtenido durante la práctica:

```hcl
{
  "environment" = "dev"
  "logging" = true
  "project" = "askit"
  "region" = "northamerica-northeast1"
  "replicas" = 2
  "tags" = tomap({
    "department" = "IT"
    "managed_by" = "terraform"
    "owner" = "platform-team"
  })
}
```

Terraform muestra `tomap()` para representar un valor de
tipo map.

Para salir de la consola:

```text
exit
```

#### 3. Terraform Plan y Apply

Cuando las variables sean utilizadas dentro de los recursos,
los siguientes comandos permitirán evaluar y aplicar la
configuración.

```powershell
terraform plan
terraform apply
```

| Comando | Comportamiento |
|---|---|
| `terraform plan` | Evalúa las variables y muestra los cambios propuestos. |
| `terraform apply` | Evalúa la configuración y aplica los cambios aprobados. |

También es posible cargar un archivo de variables específico:

```powershell
terraform plan -var-file="production.tfvars"
```

Esto permite utilizar diferentes configuraciones para distintos
entornos, siempre que exista el archivo indicado.

> Durante el REQ-02 únicamente se ejecutaron `terraform validate`
> y `terraform console`. Los comandos `plan` y `apply` se incluyen
> como referencia para los siguientes requerimientos.

### Lecciones aprendidas

- Las variables separan la configuración de sus valores.
- `type` permite restringir el tipo de dato esperado.
- `description` documenta el propósito de cada variable.
- `terraform.tfvars` permite asignar valores automáticamente.
- Las referencias `var.*` permiten evitar el hardcoding.
- String Interpolation permite construir cadenas dinámicas.
- `terraform console` permite comprobar valores y expresiones
  sin aplicar cambios en la infraestructura.

### Documentación oficial

- [Input Variables](https://developer.hashicorp.com/terraform/language/values/variables)
- [Types and Values](https://developer.hashicorp.com/terraform/language/expressions/types)
- [References to Values](https://developer.hashicorp.com/terraform/language/expressions/references)
- [Terraform Console](https://developer.hashicorp.com/terraform/cli/commands/console)
- [Terraform Validate](https://developer.hashicorp.com/terraform/cli/commands/validate)

---

==================================================================================================
==================================================================================================

## REQ-03 — Random Provider

**Estado:** ✅ Completado

### Objetivo

Generar un identificador aleatorio compuesto por dos palabras
mediante `random_pet` y utilizarlo para construir dinámicamente
el nombre de un archivo de configuración.

### Random Provider

Permite generar valores aleatorios que pueden ser utilizados
por otros recursos de Terraform.

| Resource | Propósito | Ejemplo |
|---|---|---|
| `random_pet` | Generar nombres aleatorios | `hot-dove` |
| `random_string` | Generar cadenas aleatorias | `x8k2Lp` |
| `random_integer` | Generar números aleatorios | `527` |
| `random_password` | Generar contraseñas aleatorias | `K8$mZ!2p` |
| `random_uuid` | Generar identificadores UUID | `550e8400-e29b-41d4-a716-446655440000` |

En este requerimiento utilizamos `random_pet` porque permite
generar identificadores legibles.

### Implementación — `main.tf`

```hcl
# Generación del identificador aleatorio

resource random_pet identifier {
  length    = 2
  separator = "-"
}

# Generación del archivo de configuración

resource local_file configuration {
  filename = "generated/${var.project_name}-${var.environment}-${random_pet.identifier.id}.txt"
  content  = "Project: ${var.project_name}"
}
```

### Conceptos aplicados

#### Random Pet

| Argumento o atributo | Descripción |
|---|---|
| `length` | Define la cantidad de palabras que serán generadas. |
| `separator` | Define el carácter separador entre las palabras. |
| `id` | Atributo que contiene el identificador generado. |

Para obtener el identificador, utilizamos la siguiente referencia:

```hcl
random_pet.identifier.id
```

Su estructura es:

```text
random_pet   .   identifier   .   id
     │                │            │
Resource Type    Resource Name   Attribute
```

#### String Interpolation

Permite combinar variables y referencias dentro de una cadena
de texto mediante la sintaxis `${}`.

```hcl
"${var.project_name}-${var.environment}-${random_pet.identifier.id}.txt"
```

| Referencia | Valor obtenido |
|---|---|
| `var.project_name` | askit |
| `var.environment` | dev |
| `random_pet.identifier.id` | hot-dove |

Resultado final:

```text
askit-dev-hot-dove.txt
```

#### Implicit Dependency

El recurso `local_file.configuration` necesita el identificador
generado por `random_pet.identifier`.

Terraform reconoce esta dependencia automáticamente mediante
la referencia utilizada en `filename`.

```text
random_pet.identifier
         │
         ▼
Genera: hot-dove
         │
         ▼
local_file.configuration
         │
         ▼
generated/askit-dev-hot-dove.txt
```

No es necesario utilizar `depends_on`, porque Terraform puede
determinar automáticamente el orden de ejecución.

### Ejecución y validación

#### 1. Terraform Plan

Se ejecutó:

```powershell
terraform plan
```

Resultado obtenido:

```text
Plan: 2 to add, 0 to change, 0 to destroy.
```

Durante el Plan se observaron los siguientes atributos:

```hcl
# random_pet.identifier
id = (known after apply)

# local_file.configuration
filename = (known after apply)
```

La expresión `(known after apply)` indica que Terraform todavía
no conoce el valor definitivo del atributo.

El identificador aleatorio será generado durante el Apply
y posteriormente utilizado para construir el nombre del archivo.

#### 2. Terraform Apply

Se ejecutó:

```powershell
terraform apply
```

Después de revisar el Plan, se confirmó la operación
introduciendo `yes`.

Resultado obtenido:

```text
random_pet.identifier: Creating...
random_pet.identifier: Creation complete after 0s [id=hot-dove]

local_file.configuration: Creating...
local_file.configuration: Creation complete after 0s

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

Se comprobó que Terraform creó primero el recurso `random_pet`
y posteriormente el recurso `local_file`, respetando la
dependencia implícita.

### Resultado final

| Elemento | Resultado |
|---|---|
| Identificador generado | `hot-dove` |
| Archivo generado | `askit-dev-hot-dove.txt` |
| Directorio | `generated/` |
| Recursos creados | 2 |

Contenido del archivo generado:

```text
Project: askit
```

### Terraform State

Durante el primer Apply se generó el archivo `terraform.tfstate`.

Este archivo registra el estado de los recursos administrados,
incluyendo el identificador generado por `random_pet`.

```text
terraform.tfstate
├── random_pet.identifier
└── local_file.configuration
```

El identificador `hot-dove` se conserva en el State mientras
el recurso no sea reemplazado.

Por esta razón, ejecutar nuevamente `terraform apply` sin
cambios en la configuración no genera un nuevo identificador.

> El archivo Terraform State puede contener información sensible
> y no debe almacenarse directamente en un repositorio Git.

### Lecciones aprendidas

- `random_pet` permite generar identificadores aleatorios legibles.
- `length` y `separator` controlan el formato del identificador.
- Los atributos de un recurso pueden ser utilizados por otros recursos.
- String Interpolation permite construir nombres dinámicamente.
- Terraform identifica y resuelve dependencias implícitas.
- Los atributos desconocidos durante el Plan se muestran como
  `(known after apply)`.
- Terraform State conserva los valores generados.
- Los identificadores aleatorios no garantizan unicidad absoluta.

### Documentación oficial

- [Random Provider](https://registry.terraform.io/providers/hashicorp/random/latest/docs)
- [Random Pet Resource](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/pet)
- [Local File Resource](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file)
- [References to Values](https://developer.hashicorp.com/terraform/language/expressions/references)
- [Terraform State](https://developer.hashicorp.com/terraform/language/state)

---


======================================================================================================================================================================================================


## REQ-04 — Data Source

**Estado:** ✅ Completado

### Objetivo

Consultar información existente mediante un Data Source e
incorporarla dinámicamente en el archivo de configuración,
evitando el hardcoding de las políticas.

### Resource vs Data Source

| Característica | Resource | Data Source |
|---|---|---|
| Declaración | `resource` | `data` |
| Propósito | Administrar recursos | Consultar información existente |
| Crear | Sí | No |
| Modificar | Según el recurso | No |
| Eliminar | Sí | No |
| Ejemplo | `resource local_file` | `data local_file` |

Un Data Source permite utilizar información existente sin
administrar el ciclo de vida de su origen.

### Archivo de origen — `policies/company-policy.txt`

Se creó manualmente el siguiente archivo:

```text
Security Policy: Enabled
Access Control: Internal Only
Data Classification: Confidential
Backup Policy: Enabled
```

### Implementación — `data.tf`

```hcl
# Lectura del archivo de políticas

data local_file company_policy {
  filename = "${path.module}/policies/company-policy.txt"
}
```

| Elemento | Descripción |
|---|---|
| `data` | Declara un Data Source. |
| `local_file` | Tipo de Data Source del provider Local. |
| `company_policy` | Nombre interno del Data Source. |
| `filename` | Ruta del archivo que será consultado. |
| `path.module` | Ruta del módulo donde se encuentra la configuración. |

Para acceder al contenido recuperado se utiliza:

```hcl
data.local_file.company_policy.content
```

Estructura de la referencia:

```text
data  .  local_file  .  company_policy  .  content
  │           │                │              │
Data      Data Type        Data Name      Attribute
```

### Implementación — `main.tf`

Se modificó el recurso existente del REQ-03 para incorporar
el contenido recuperado mediante el Data Source.

```hcl
# Generación del identificador aleatorio

resource random_pet identifier {
  length    = 2
  separator = "-"
}

# Generación del archivo de configuración

resource local_file configuration {
  filename = "generated/${var.project_name}-${var.environment}-${random_pet.identifier.id}.txt"

  content = <<-EOT
    Project: ${var.project_name}

    ${data.local_file.company_policy.content}
  EOT
}
```

#### Heredoc (<<-EOT)

Permite definir cadenas de texto de múltiples líneas.

```hcl
content = <<-EOT
  First line
  Second line
EOT
```

El operador `<<-` permite eliminar la indentación inicial
común del contenido.

Es útil para generar archivos de configuración, scripts,
políticas y documentos de texto.

### Flujo de ejecución

```text
policies/company-policy.txt
            │
            ▼
data.local_file.company_policy
            │
            │ Recupera el atributo content
            ▼
local_file.configuration
            ▲
            │
random_pet.identifier
            │
            ▼
generated/askit-dev-hot-dove.txt
```

Terraform identifica automáticamente las dependencias mediante
las referencias utilizadas dentro del recurso.

### Ejecución y validación

#### 1. Terraform Plan

```powershell
terraform plan
```

Durante la ejecución se observaron dos operaciones importantes:

| Operación | Descripción |
|---|---|
| `Reading` | Consulta información mediante un Data Source. |
| `Refreshing state` | Comprueba el estado actual de los recursos existentes. |

Resultado obtenido:

```text
Plan: 1 to add, 0 to change, 1 to destroy.
```

#### Símbolos de Terraform Plan

| Símbolo | Operación | Descripción |
|---|---|---|
| `+` | Create | Crear un recurso nuevo. |
| `-` | Destroy | Eliminar un recurso existente. |
| `~` | Update | Actualizar un recurso existente. |
| `-/+` | Replace | Eliminar y posteriormente crear el reemplazo. |
| `+/-` | Replace | Crear el reemplazo antes de eliminar el anterior. |
| `<=` | Read | Consultar un Data Source. |

#### Resource Replacement

Durante el Plan apareció:

```hcl
# local_file.configuration must be replaced
-/+ resource "local_file" "configuration" {
  ~ content = <<-EOT # forces replacement
```

`forces replacement` indica que la modificación de un atributo
requiere reemplazar el recurso.

En este caso, el comportamiento del provider Local requiere
recrear el archivo cuando cambia su contenido.

```text
Estado actual
Project: askit
       │
       ▼
Terraform detecta cambios
       │
       ▼
Destroy (-)
       │
       ▼
Create (+)
       │
       ▼
Nuevo archivo con las políticas
```

La creación y eliminación mostradas en el Plan corresponden
al reemplazo de un mismo recurso.

El identificador `hot-dove` permanece sin cambios porque
`random_pet.identifier` no necesita ser reemplazado.

### Hashes y Resource ID

Los hashes representan el contenido de un archivo mediante
una huella digital de longitud fija.

| Atributo | Descripción |
|---|---|
| `content_md5` | Hash MD5 del contenido. |
| `content_sha1` | Hash SHA-1 del contenido. |
| `content_sha256` | Hash SHA-256 del contenido. |
| `content_sha512` | Hash SHA-512 del contenido. |

El atributo `id` del recurso `local_file` corresponde al
hash SHA-1 del contenido del archivo.

Durante el reemplazo se observó:

| Estado | Resource ID |
|---|---|
| Anterior | `d381bbd15626ed9fd8899559190af97b32887fa5` |
| Nuevo | `e18384b0cc4aa5ab9f90356b984ad1454d1642d4` |

Al modificar el contenido, también cambiaron los hashes
y el identificador del recurso.

### Guardar un Terraform Plan

Durante la ejecución apareció una advertencia indicando que
el Plan no había sido guardado mediante la opción `-out`.

| Comando | Propósito |
|---|---|
| `terraform plan` | Previsualizar los cambios. |
| `terraform plan -out=tfplan` | Generar y guardar el Plan. |
| `terraform apply` | Generar un nuevo Plan y solicitar aprobación. |
| `terraform apply tfplan` | Aplicar el Plan previamente guardado. |

Ejemplo:

```powershell
terraform plan -out=tfplan
terraform apply tfplan
```

Esta práctica es especialmente útil en pipelines CI/CD,
donde el Plan puede ser revisado y aprobado antes de ejecutarse.

> Estos comandos se incluyen como referencia. Durante este
> requerimiento se utilizó `terraform plan` sin `-out`.

### 2. Terraform Apply

```powershell
terraform apply
```

Después de revisar el Plan, se confirmó la operación con `yes`.

Resultado obtenido:

```text
local_file.configuration: Destroying...
local_file.configuration: Destruction complete after 0s
local_file.configuration: Creating...
local_file.configuration: Creation complete after 0s

Apply complete! Resources: 1 added, 0 changed, 1 destroyed.
```

### Resultado final esperado

Archivo: `generated/askit-dev-hot-dove.txt`

```text
Project: askit

Security Policy: Enabled
Access Control: Internal Only
Data Classification: Confidential
Backup Policy: Enabled
```

| Elemento | Resultado |
|---|---|
| Data Source | Consultado correctamente |
| Archivo de políticas | Sin modificaciones |
| Identificador aleatorio | Conservado |
| Archivo de configuración | Reemplazado correctamente |

### Lecciones aprendidas

- Los Data Sources permiten consultar información existente.
- `data.<type>.<name>.<attribute>` permite acceder a sus atributos.
- `path.module` permite construir rutas relativas al módulo.
- Heredoc facilita la generación de contenido multilínea.
- Algunos cambios requieren reemplazar un recurso.
- `forces replacement` identifica un cambio que requiere reemplazo.
- Los hashes permiten identificar el contenido de los archivos.
- `terraform plan -out` permite guardar un Plan para su ejecución posterior.

### Documentación oficial

- [Data Sources](https://developer.hashicorp.com/terraform/language/data-sources)
- [Local File Data Source](https://registry.terraform.io/providers/hashicorp/local/latest/docs/data-sources/file)
- [Local File Resource](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file)
- [Strings and Templates](https://developer.hashicorp.com/terraform/language/expressions/strings)
- [Terraform Plan](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Terraform Apply](https://developer.hashicorp.com/terraform/cli/commands/apply)

---

==================================================================================================
==================================================================================================


## REQ-05 — Application Configuration

**Estado:** ✅ Completado

### Objetivo

Generar un archivo de configuración dinámico utilizando
Input Variables, Random Provider, Data Sources, referencias
e interpolación de cadenas.

### Implementación — `main.tf`

```hcl
# Generación del identificador aleatorio

resource random_pet identifier {
  length    = 2
  separator = "-"
}

# Generación del archivo de configuración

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
```

### Conceptos aplicados

#### Origen de la información

| Información | Origen |
|---|---|
| Project | `var.project_name` |
| Environment | `var.environment` |
| Identifier | `random_pet.identifier.id` |
| Region | `var.region` |
| Replicas | `var.replicas` |
| Logging | `var.enable_logging` |
| Tags | `var.tags` |
| Company Policies | `data.local_file.company_policy.content` |

Toda la información se obtiene dinámicamente mediante
referencias, evitando valores configurables escritos
directamente dentro del recurso.

#### Acceso a elementos de un Map

Inicialmente se intentó interpolar directamente la variable
`tags` dentro del contenido del archivo.

**Incorrecto:**

```hcl
TAGS
${var.tags}
```

Esto no funciona porque `var.tags` es de tipo `map(string)`
y Terraform no puede convertir directamente toda la
colección en una cadena de texto.

**Correcto:**

```hcl
TAGS
Owner: ${var.tags["owner"]}
Department: ${var.tags["department"]}
Managed By: ${var.tags["managed_by"]}
```

Cada elemento del Map puede ser consultado mediante su clave.

| Expresión | Resultado |
|---|---|
| `var.tags["owner"]` | `"platform-team"` |
| `var.tags["department"]` | `"IT"` |
| `var.tags["managed_by"]` | `"terraform"` |

También es posible acceder mediante la notación de punto:

```hcl
var.tags.owner
```

Ambas expresiones recuperan el mismo valor.

#### Conversión automática de tipos

Terraform puede convertir tipos primitivos en cadenas de texto
durante una interpolación.

| Tipo | Expresión | Texto generado |
|---|---|---|
| `string` | `${var.project_name}` | askit |
| `number` | `${var.replicas}` | 2 |
| `bool` | `${var.enable_logging}` | true |
| `map(string)` | `${var.tags}` | Error de interpolación |

Para interpolar un Map se debe acceder a sus elementos
individualmente o convertir la colección mediante una
función apropiada.

### Flujo de ejecución

```text
terraform.tfvars        policies/company-policy.txt
       │                            │
       ▼                            ▼
Input Variables                Data Source
       │                            │
       │    Random Provider         │
       │           │                │
       └───────────┼────────────────┘
                   │
                   ▼
          local_file.configuration
                   │
                   ▼
       generated/askit-dev-hot-dove.txt
```

El recurso `local_file.configuration` integra toda la información
y genera el archivo mediante String Interpolation y Heredoc.

### Ejecución y validación

#### 1. Terraform Plan

```powershell
terraform plan
```

Resultado obtenido:

```text
Plan: 1 to add, 0 to change, 1 to destroy.
```

Terraform detectó cambios en el atributo `content` del
recurso `local_file.configuration`, por lo que fue necesario
reemplazarlo.

El recurso `random_pet.identifier` permaneció sin cambios,
conservando el identificador `hot-dove`.

#### 2. Terraform Apply

```powershell
terraform apply
```

Después de revisar los cambios, se confirmó la operación
introduciendo `yes`.

Resultado obtenido:

```text
local_file.configuration: Destroying...
local_file.configuration: Destruction complete after 0s
local_file.configuration: Creating...
local_file.configuration: Creation complete after 0s

Apply complete! Resources: 1 added, 0 changed, 1 destroyed.
```

### Resultado final

Archivo generado: `generated/askit-dev-hot-dove.txt`

```text
APPLICATION CONFIGURATION

Project: askit
Environment: dev
Identifier: hot-dove
Region: northamerica-northeast1
Replicas: 2
Logging: true

TAGS
Owner: platform-team
Department: IT
Managed By: terraform

COMPANY POLICIES
Security Policy: Enabled
Access Control: Internal Only
Data Classification: Confidential
Backup Policy: Enabled
```

El archivo generado fue verificado desde VS Code.

### Criterios de aceptación

- [x] Utilizar el recurso `local_file`.
- [x] Generar dinámicamente el nombre del archivo.
- [x] Incorporar todas las Input Variables.
- [x] Utilizar el identificador del Random Provider.
- [x] Acceder correctamente a los elementos del Map.
- [x] Incorporar las políticas mediante el Data Source.
- [x] Evitar el hardcoding de valores configurables.
- [x] Ejecutar exitosamente Terraform Plan y Apply.

### Lecciones aprendidas

- Los Maps no pueden interpolarse directamente como texto.
- Los elementos de un Map pueden consultarse mediante sus claves.
- Terraform convierte automáticamente los tipos primitivos
  necesarios durante la interpolación.
- Un recurso puede consumir información de múltiples fuentes.
- Heredoc permite construir archivos de configuración multilínea.
- Cambiar el contenido de `local_file` requiere su reemplazo.
- Reemplazar un recurso no implica reemplazar sus dependencias.

### Documentación oficial

- [Local File Resource](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file)
- [Types and Values](https://developer.hashicorp.com/terraform/language/expressions/types)
- [Strings and Templates](https://developer.hashicorp.com/terraform/language/expressions/strings)
- [References to Values](https://developer.hashicorp.com/terraform/language/expressions/references)

---


==================================================================================================
==================================================================================================


## REQ-06 — Dependencies

**Estado:** ✅ Completado

### Objetivo

Implementar dependencias implícitas y explícitas para controlar
el orden de ejecución de los recursos administrados por Terraform.

### Tipos de dependencias

| Característica | Implicit Dependency | Explicit Dependency |
|---|---|---|
| Detección | Automática | Manual |
| Referencia a atributos | Sí | No es necesaria |
| `depends_on` | No requerido | Requerido |
| Recomendación | Preferida | Cuando no puede inferirse la dependencia |

### Implicit Dependency

Terraform detecta automáticamente una dependencia cuando un
recurso utiliza un atributo de otro recurso o Data Source.

En nuestro proyecto, `local_file.configuration` utiliza
las siguientes referencias:

```hcl
random_pet.identifier.id
data.local_file.company_policy.content
```

Estas referencias permiten que Terraform determine
automáticamente las dependencias necesarias.

No se requiere utilizar `depends_on`.

### Explicit Dependency

Se utiliza cuando un recurso depende de otro, pero no
consume directamente ninguno de sus atributos.

Terraform permite declarar esta relación mediante el
meta-argumento `depends_on`.

### Implementación — `main.tf`

Se agregó el siguiente recurso a la configuración existente:

```hcl
# Generación del archivo de confirmación del deployment

resource local_file deployment_ready {
  filename = "generated/deployment-ready.txt"

  content = <<-EOT
    Deployment completed successfully.
    Managed by Terraform.
  EOT

  # Explicit Dependency
  depends_on = [local_file.configuration]
}
```

La siguiente declaración establece que Terraform debe completar
las operaciones correspondientes al archivo principal antes
de operar sobre `deployment_ready`.

```hcl
depends_on = [local_file.configuration]
```

`depends_on` recibe una lista de referencias a recursos o
módulos, sin necesidad de especificar sus atributos.

### Dependency Graph

Terraform construye internamente un gráfico de dependencias
para determinar el orden de ejecución de los recursos.

```mermaid
graph TD
    A[random_pet.identifier] --> C[local_file.configuration]
    B[data.local_file.company_policy] --> C
    C --> D[local_file.deployment_ready]
```

Este diagrama representa el orden lógico de creación.

Los recursos independientes pueden ejecutarse en paralelo.

### Ejecución y validación

#### 1. Terraform Plan

```powershell
terraform plan
```

Resultado:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

Solamente se requiere crear el nuevo recurso porque los
recursos de los cuales depende ya existen.

#### 2. Terraform Apply

```powershell
terraform apply
```

Resultado obtenido:

```text
local_file.deployment_ready: Creating...
local_file.deployment_ready: Creation complete after 0s

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

### Terraform Graph

Permite consultar gráficamente las relaciones de dependencia
identificadas por Terraform.

```powershell
terraform graph
```

El comando devuelve el gráfico en formato DOT, utilizado
por herramientas de visualización como Graphviz.

Resultado obtenido:

```dot
digraph G {
  rankdir = "RL";
  node [shape = rect, fontname = "sans-serif"];

  "data.local_file.company_policy" [label="data.local_file.company_policy"];
  "local_file.configuration" [label="local_file.configuration"];
  "local_file.deployment_ready" [label="local_file.deployment_ready"];
  "random_pet.identifier" [label="random_pet.identifier"];

  "local_file.configuration" -> "data.local_file.company_policy";
  "local_file.configuration" -> "random_pet.identifier";
  "local_file.deployment_ready" -> "local_file.configuration";
}
```

#### Interpretación del resultado

| Elemento | Descripción |
|---|---|
| `digraph` | Directed Graph o gráfico dirigido. |
| `rankdir = "RL"` | Orientación gráfica de derecha a izquierda. |
| `node` | Configuración visual de los nodos. |
| `->` | Representa una relación de dependencia. |

En el formato DOT generado por Terraform, las flechas
apuntan hacia el recurso del cual se depende.

Por ejemplo:

```dot
"local_file.deployment_ready" -> "local_file.configuration";
```

Significa que `deployment_ready` depende de `configuration`.

Las relaciones confirmadas fueron:

| Recurso dependiente | Dependencia | Tipo |
|---|---|---|
| `configuration` | `company_policy` | Implícita |
| `configuration` | `identifier` | Implícita |
| `deployment_ready` | `configuration` | Explícita |

### Resultado final

```text
generated/
├── askit-dev-hot-dove.txt
└── deployment-ready.txt
```

Contenido de `deployment-ready.txt`:

```text
Deployment completed successfully.
Managed by Terraform.
```

### Consideraciones importantes

- El orden de declaración de los bloques resource dentro
  de main.tf no determina el orden de ejecución.
- Terraform utiliza el Dependency Graph para resolver
  las dependencias.
- Los recursos independientes pueden ejecutarse en paralelo.
- Cuando se eliminan recursos dependientes y sus dependencias,
  Terraform respeta el orden inverso correspondiente.
- `depends_on` controla el orden de las operaciones, pero
  no obliga a recrear un recurso si cambia su dependencia.
- Un archivo de confirmación no constituye por sí solo
  una comprobación del estado real de una aplicación.

### Lecciones aprendidas

- Las referencias generan dependencias implícitas.
- `depends_on` permite declarar dependencias explícitas.
- Las dependencias implícitas deben utilizarse siempre
  que sea posible.
- `terraform graph` permite inspeccionar las relaciones
  sin modificar los recursos.
- Una dependencia existente no necesita recrearse para
  satisfacer la creación de un nuevo recurso dependiente.

### Documentación oficial

- [Resource Dependencies](https://developer.hashicorp.com/terraform/language/resources/configure#specify-resource-dependencies)
- [depends_on](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on)
- [Dependency Graph](https://developer.hashicorp.com/terraform/internals/graph)
- [Terraform Graph](https://developer.hashicorp.com/terraform/cli/commands/graph)

---

==================================================================================================
==================================================================================================

## REQ-07 — Lifecycle Rules

**Estado:** ✅ Completado

### Objetivo

Proteger el recurso encargado de generar `deployment-ready.txt`,
impidiendo que Terraform lo destruya mientras el recurso y su
regla de protección permanezcan declarados en la configuración.

### Lifecycle Rules

El bloque `lifecycle` permite controlar determinados
comportamientos de Terraform durante el ciclo de vida
de los recursos.

| Regla | Propósito |
|---|---|
| `create_before_destroy` | Crea el reemplazo antes de eliminar el recurso anterior. |
| `prevent_destroy` | Rechaza operaciones que requieren destruir el recurso. |
| `ignore_changes` | Ignora cambios en los atributos especificados al planificar actualizaciones. |

#### Regla seleccionada

Se seleccionó `prevent_destroy` porque el objetivo es impedir
la destrucción del recurso y no modificar el orden de
reemplazo ni ignorar cambios en sus atributos.

### Implementación — `main.tf`

Se modificó el recurso implementado en el REQ-06,
incorporando el bloque `lifecycle`.

```hcl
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
```

El único cambio realizado fue agregar:

```hcl
lifecycle {
  prevent_destroy = true
}
```

### Comportamiento de prevent_destroy

| Operación | Resultado |
|---|---|
| Creación inicial | Permitida |
| Actualización sin reemplazo | Permitida |
| Reemplazo del recurso | Bloqueado |
| Destrucción mediante Terraform | Bloqueada |
| Eliminación manual del archivo | No protegida |
| Eliminación del recurso de la configuración | No protegida |

En el caso de `local_file`, modificar su contenido requiere
reemplazar el recurso. Por lo tanto, este cambio también
será bloqueado mientras `prevent_destroy` esté habilitado.

### Ejecución y validación

Para comprobar la protección sin destruir los recursos,
se ejecutó:

```powershell
terraform plan -destroy
```

La opción `-destroy` permite generar un Plan de destrucción
sin aplicar sus operaciones.

Resultado obtenido:

```text
# local_file.deployment_ready will be destroyed
- resource "local_file" "deployment_ready" {
    ...
  }

Plan: 0 to add, 0 to change, 1 to destroy.

Error: Instance cannot be destroyed

Resource local_file.deployment_ready has
lifecycle.prevent_destroy set, but the plan calls
for this resource to be destroyed.
```

Aunque Terraform identificó una operación de destrucción,
la regla `prevent_destroy` provocó que el Plan fallara.

La destrucción nunca fue ejecutada.

### Flujo de protección

```mermaid
flowchart TD
    A[terraform plan -destroy] --> B[Evaluar destrucción]
    B --> C{prevent_destroy habilitado?}
    C -->|Sí| D[Instance cannot be destroyed]
    C -->|No| E[Destrucción planificada]
    D --> F[Plan rechazado]
    E --> G[Esperar ejecución del Apply]
```

### Diferencia entre Plan y Destroy

| Comando | Comportamiento |
|---|---|
| `terraform plan` | Previsualiza los cambios necesarios. |
| `terraform plan -destroy` | Previsualiza la destrucción de recursos. |
| `terraform destroy` | Ejecuta la destrucción tras su aprobación. |

Para este requerimiento solamente se utilizó
`terraform plan -destroy`, evitando operaciones destructivas.

### Resultado final

| Validación | Resultado |
|---|---|
| Configuración de Lifecycle Rule | Correcta |
| Regla seleccionada | `prevent_destroy` |
| Recurso protegido | `local_file.deployment_ready` |
| Intento de destrucción | Bloqueado |
| Error esperado | `Instance cannot be destroyed` |
| Recursos destruidos | 0 |

### Consideraciones importantes

- `prevent_destroy` se evalúa durante la planificación.
- No es necesario ejecutar Apply para activar esta protección.
- La regla no impide eliminaciones realizadas fuera de Terraform.
- Eliminar el bloque del recurso de la configuración elimina
  también esta protección.
- `prevent_destroy` debe utilizarse cuidadosamente porque
  puede bloquear cambios que requieran reemplazar un recurso.
- El error obtenido durante la prueba es el resultado esperado,
  ya que confirma que la protección funciona correctamente.

### Lecciones aprendidas

- Lifecycle Rules permiten controlar el ciclo de vida
  de los recursos.
- `create_before_destroy` modifica el orden de reemplazo.
- `ignore_changes` ignora cambios en atributos específicos.
- `prevent_destroy` protege contra destrucciones planificadas.
- Un Plan de destrucción permite realizar pruebas sin eliminar
  recursos.
- Un error de Terraform puede ser un resultado esperado
  cuando se están validando mecanismos de protección.

### Documentación oficial

- [Lifecycle Rules](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle)
- [Manage Resource Lifecycle](https://developer.hashicorp.com/terraform/tutorials/state/resource-lifecycle)
- [Terraform Plan](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Terraform Destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy)

---