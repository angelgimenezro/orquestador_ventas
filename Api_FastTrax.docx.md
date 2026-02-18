  
**Integración DropShipping/Fastrax \- Versión 1.1.8**

Este manual tiene la función de detallar los parámetros enviados y recibidos de la API de integración del DropShipping Fastrax.  
Al final del manual se tiene un ejemplo simple de como enviar y recibir datos del API.

URL Homologación: https://sisfxapi.fastrax.com.py:60253/MarketPlace/production.php? Código: XXXX	Pass: XXXXXXXXXXXXXX

Código: Solicite a su vendedor Pas: Solicite a su vendedor

* Los parámetros código y seña son los informados por Fastrax para el usuario.

* Todo el envío es realizado por POST  
* El retorno es formateado en JSON (JavaScript Object Notation)  
* Los scripts solamente serán accesados por el ip predeterminado, y apenas 1 por usuario  
* El tránsito es en SSL, pero sin certificado autenticado  
* El link para homologación: Solicite a su vendedor  
* El link para producción: Solicite a su vendedor

| 1 | Consulta de productos |
| :---- | :---- |
| 2 | Detalles de productos |
| 3 | Imagen vinculada al producto |
| 4 | Consulta de productos por página |
| 10 | Versión de la API |
| 11 | Consulta de saldo y precio |
| 12 | Enviar pedido |
| 13 | Consultar pedido |
| 15 | Facturar pedido |
| 16 | Borrar pedido no facturado |
| 22 | Modificación de Datos y Saldos |
| 31 | Consultar Pedidos no facturados |
| 91 | Consultar Categorías |
| 92 | Consultar Marcas |
| 93 | Consultar Grupos del Sistema |
| 94 | Imagenes en Base64 |
| 98 | Consulta de saldos, precios y activos |
| 99 | Consultar productos alterados |

* En el modo de homologación, acepta el método GET, y no chequea el ip de origen Operaciones:

1. #  **Parámetros para consulta de producto:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (1-consultar disponibles) |
| sku | Caracter (13) | Sku del ítem (si es vacío, retorna todos los disponibles, si es más de 1, separar por comas) |
| blo | Caracter(1) | Situación de bloqueo (B \-bloqueados, N-No bloqueado, T o vacío todos. Apenas cuando SKU está vacío |
| mar | Caracter (100) | Una o más marcas, separadas por coma |
| cat | Caracter (100) | Una o más categorías, separadas por coma |
| gru | Caracter (100) | Uno o más grupos, separados por coma |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | Caracter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |
| sku | Caracter (13) | Sku del ítem |
| sta | Entero(3) | Ok para el ecommerce y con saldo Sin saldo en el Sistema Bloqueado en el Sistema Sku no es de Sistema No existe en Sistema |
| sal | Entero(10) | Saldo Disponible |
| grd | Vector | Vector conteniendo los detalles \[\[nombre1,valor1,nombre2,valor2,saldo\], \[nombre1,valor1,nombre2,valor2,saldo\],...\] |
| crc | Entero(12) | Checksum de los datos relevantes alterados (imágenes, bloqueado, nombre, precio, descripción detallada, breve |

|  |  | descripción, link fabricante, link video, dimensiones, peso, stock visible, grupo, grupo web, marca) Se alguno de los ítems es alterado, el crc muda. |
| :---- | :---- | :---- |
| slj | Vector | Contiene los saldos separados por loja Ej: \[{“1”:150},{”3”:25}\] Loja 1 (Ciudad del Este) \=\> saldo 150 Loja 2 (Asunción) \=\> saldo 25 |

2. #  **Parámetros para detalles del producto:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (2-Detallar productos) |
| sku | Caracter (13) | Sku del ítem (más de un sku, separado por coma) |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento de recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento de retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | Caracter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

Obs: Los campos caracter están codificados por la función urlencode

| sku | Caracter (13) | Sku del ítem |
| :---- | :---- | :---- |
| sta | Entero (3) | Ok para el Ecommerce y con saldo Sin Saldo en Sistema 2-Bloqueado en Sistema 9-No existe en Sistema |
| sal | Entero (10) | Saldo en Sistema |
| blo | Entero (1) | Bloqueado |
| nom | Caracter (100) | Descripción del producto |
| img | Entero (2) | Número de imágenes |
| pre | Decimal (10,2) | Precio de venta |

| prm | Decimal (10,2) | Precio promocional |
| :---- | :---- | :---- |
| des | Texto | Descripción detallada do producto |
| bre | Texto | Breve descripción do producto |
| ufa | Caracter (200) | Url Fabricante |
| uvi | Caracter (200) | Url Vídeo |
| car | Texto | Características, separadas por : y ;. Ej: Color: Amarillo; Tamaño: Único; Tejido: Algodón |
| alt | Decimal (10,3) | Altura |
| lgr | Decimal (10,3) | Largura |
| pfd | Decimal (10,3) | Profundidad |
| pes | Decimal (10,3) | Peso |
| cat | Entero (4) | Categoría de Sistema |
| caw | Entero (4) | Categoría de la WEB, separada por coma |
| mar | Entero (4) | Marca |
| grd | Vector | Vector conteniendo los detalles \[\[nombre1,valor1,nombre2,valor2,saldo\], \[nombre1,valor1,nombre2,valor2,saldo\],...\] |
| sij | Vector | Contiene los saldos separados por loja Ej: \[{“1”:150},{”3”:25}\] Loja 1 (Ciudad del Este) \=\> saldo 150 Loja 2 (Asunción) \=\> saldo 25 |

3. #  **Parámetros para imagen del producto:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (3-Imagem del producto) |
| sku | Caracter (13) | Sku del ítem |
| img | Entero (2) | Número de la imagen |

Esta consulta de la imagen puede ser usada sin SSL (http) para agilizar los datos.

Retorna la imagen solicitada. Si la imagen no existe, o los parámetros son inválidos, o hay un error en el proceso, retorna vacío.

4. #  **Parámetros para consulta de producto por página:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (1-consultar disponibles) |
| blo | Caracter (1) | Situación de bloqueo (B –bloqueados, N \-No bloqueado, T o vacío todos. |
| tam | Entero (10) | Número de ítems por página |
| pag | Entero (10) | Numero de la página. Si es omitida, vuelve apenas la cantidad de páginas |
| mar | Caracter (100) | Una o más marcas, separadas por coma |
| cat | Caracter (100) | Una o más categorías, separadas por coma |
| gru | Caracter (100) | Uno o más grupos, separados por coma |

Retorna un vector con las siguientes características  
Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | Caracter (100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

Segundo elemento: página actual y total de páginas

| pgs | Entero(10) | Total de páginas |
| :---- | :---- | :---- |
| pag | Entero(10) | Página actual |

Tercer elemento en adelante retorna los ítems:

| sku | Caracter (13) | Sku del ítem |
| :---- | :---- | :---- |
| sta | Entero (3) | Ok para el Ecommerce y con saldo Sin Saldo en Sistema |
|  |  | 2-Bloqueado en Sistema 8-Sku no es del Sistema 9-No existe en Sistema |
| Sal | Entero(10) | Saldo Disponible |
| grd | Vector | Vector conteniendo los detalles: \[\[nombre1,valor1,nombre2,valor2,sa ldo\], \[nombre1,valor1,nombre2,valor2,sal do\],...\] |
| crc | entero(12) | Checksum de los datos relevantes alterados (imágenes, bloqueado, nombre, precio, descripción detallada, breve descripción, link fabricante, link video, dimensiones, peso, saldos visibles, grupo, grupo web, marca) Se alguno de los ítems es alterado, el crc muda. |
| slj | Vector | Contiene los saldos separados por loja Ej: \[{“1”:150},{”3”:25}\] Loja 1 (Ciudad del Este) \=\> saldo 150 Loja 2 (Asunción) \=\> saldo 25 |

10. #  **Versión de la API:**

| ope | Entero (2) | Operación (10-Versión de la API) |
| :---- | :---- | :---- |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | 0-ok 99-Error indeterminado |
| cestatus | caracter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| ver | Decimal(3,2) | Versión de la API |
| :---- | :---- | :---- |
| dat | DateTime | Fecha y hora de la Versión |

11. # **Parámetros para consulta de saldo y precio:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (11-Detallar productos para venta) |
| sku | Caracter (13) | Sku del ítem (más de 1 sku, separado por comas) |
| mar | Caracter (100) | Una o mas marcas, separadas por coma |
| cat | Caracter (100) | Una o mas categorías, separadas por coma |
| gru | Caracter (100) | Uno o mas grupos, separados por coma |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | caracter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| sku | Caracter (13) | Sku del ítem |
| :---- | :---- | :---- |
| sta | entero(3) | Ok para el ecommerce y con saldo Sin saldo en el Sistema Bloqueado en el Sistema |
| sal | entero(10) | Saldo en Sistema |
| grd | Vector | Vector conteniendo los detalles \[\[nombre1,valor1,nombre2,valor2,saldo\], \[nombre1,valor1,nombre2,valor2,saldo\],...\] |
| pre | Decimal(10,2) | Precio de venta |
| prm | Decimal(10,2) | Precio Promocional |

12. #  **Parámetros para enviar pedido:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (12-Enviar Pedido) |
| ped | caracter(20) | Pedido generado por el ecommerce (opcional) |
| sku | Caracter (13) | Sku del ítem (más de un sku, separado por coma) Ex: 17,130,1220995 |
| gra | Caracter(40) | Grades, separado por comas. Puede ser omitido no habiendo grade. En el caso de varios ítems, los que no tienen grade deben ser pasado vacíos. Ex: 39|, ,40|Blanco, Rojo| |
| qtd | Entero(4) | Cantidad vendida (separado por comas, obedeciendo la secuencia del sku) Ex: 1,1,3 |
| pgt | Entero(1) | 1-Tarjeta 2-Boleta 3-Otros |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL Pedido ya existe en el Sistema Error en la creación del pedido en Sistema Producto no existe o saldo es insuficiente para venta en el momento del pedido Cliente no es válido Cliente bloqueado 81- Plazo de días para bloqueo del pedido no aceptado por Sistema 99- Error indeterminado |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| ped | entero(10) | Número del pedido generado en el Sistema |
| :---- | :---- | :---- |
| emi | caracter(19) | Fecha y hora de emisión en Sistema (yyyy-mm-dd hh:mm:ss) |
| ite | entero(10) | Número total de ítems |
| val | Decimal(10,2) | Valor del pedido |

13. #  **Parámetros para consultar pedido:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (13-Consultar Pedido) |
| ped | caracter(20) | Pedido generado por ecommerce (opcional. Si es omitido, informar pedido de Sistema) |
| pdc | Entero(10) | Pedido generado por Sistema (opcional. Si es omitido, informar pedido del ecommerce) |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL Pedido no existe en Sistema Pedido existe, pero no fue generado por ecommerce Pedido borrado por plazo vencido Pedido borrado por Sistema 99- Error indeterminado |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

Encabezado

| pdc | entero(10) | Número de pedido generado en Sistema |
| :---- | :---- | :---- |
| ped | Caracter(20) | Número de pedido generado por ecommerce |
| emi | caracter(19) | Fecha y hora de emisión en Sistema (yyyy-mm-dd hh:mm:ss) |
| ite | entero(10) | Número total de ítems |
| val | Decimal(10,2) | Valor del pedido |

| sit | Entero(2) | \- Emitido \- Borrado \- Pagado \- Separando \- Separado \- Expedido \- Entregado \- En Rma \- Devuelto |
| :---- | :---- | :---- |
| can | Caracter(19) | Fecha y hora de cancelación |
| pag | Caracter(19) | Fecha y hora de pago |
| spi | Caracter(19) | Fecha y hora de inicio de separación |
| spf | Caracter(19) | Fecha y hora de final de separación |
| exp | Caracter(19) | Fecha y hora de la expedición |
| ent | Caracter(19) | Fecha y hora de la entrega |
| dev | Caracter(19) | Fecha y hora de la devolución |
| rmi | Caracter(19) | Fecha y hora de la recepción en RMA |
| rmf | Caracter(19) | Fecha y hora de salida de RMA |

Items (un vector por producto)

| sku | Entero(10) | Sku del ítem |
| :---- | :---- | :---- |
| qtd | Entero(4) | Cantidad |
| val | Decimal(10,2) | Valor unitario del ítem |

15. #  **Parámetros facturar (confirmar el pedido):**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (15-Facturar el pedido) |
| ped | Caracter(20) | \*Número del pedido generado por ecommerce |
| pdc | Entero(10) | \*Pedido generado por Sistema |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL Pedido no existe en Sistema Pedido existe, pero no fue generado por ecommerce Pedido borrado 74- Inconsistencia en los datos del pedido del Sistema 80- Pedido ya facturado 99- Error indeterminado |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

16. #  **Parámetros borrar (solamente los que no fueron facturados):**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (16-Borrar pedido) |
| ped | Caracter(20) | \*Número de pedido generado por ecommerce |
| pdc | Entero(10) | \*Pedido generado por Sistema |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |

| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL Pedido no existe en Sistema Pedido existe, pero no fue generado por ecommerce Pedido borrado 74- Inconsistencia en los datos del pedido del Sistema 80- Pedido ya facturado 99- Error indeterminado |
| :---- | :---- | :---- |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

# **22- Modificación de Datos y Saldos:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (22-Modificación de Datos y Saldos) |
| ord | Entero (10) | Orden final ya guardada, Si es omitido genera una nueva orden basada en los datos actuales, comparando con el anterior |
| odi | Entero (10) | Orden inicial ya guardada, Considera “ord-1” si no es informado, Solo serán guardados las ultimas 30 operaciones |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros incorrectos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL Pedido no existe en Sistema Pedido existe, pero no fue generado por ecommerce Pedido borrado 74- Inconsistencia en los datos del pedido 80- Pedido ya facturado 99- Error indeterminado |
| cestatus | caracter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| ord | Entero (10) | Número final de orden de la modificación |
| :---- | :---- | :---- |
| odi | Entero (10) | Numero inicial del orden de comparación |
| qua | Entero (10) | Cantidad de Items que tienen modificaciones |
| dat\_ord | Fecha | Fecha del número final de la orden |
| alt | Vector | Vector con Items modifricados Sku (entero) Código del producto dad (logico) Si tuvo modificaciones (excluido saldo) sal (logico) Si tuvo modificación de saldo de Stock. |

# **31-Pedidos no facturados**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (31-Pedidos no facturados) |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación Bloqueada 40- Parámetros inválidos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

Obs: Los campos caracter están codificados por la función urlencode

| pdc | entero(10) | Número de pedido generado en Sistema |
| :---- | :---- | :---- |
| ped | Caracter(20) | Número de pedido generado por ecommerce |
| emi | caracter(19) | Fecha y hora de emisión en Sistema (yyyy-mm-dd hh:mm:ss) |
| day | entero(2) | Días para bloqueo del pedido |

91. #  **Categorías:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (91-Categorias) |

| dat | Caracter (19) | Fecha y hora para realizar la consulta de productos alterados posteriores Formato: AAAA-MM-DD HH:MM:SS año, mes, día, hora, minuto, segundo Ej Para la fecha mínima “01/01/2018 00:00:00” → 2018-01-01 00:00:00 |
| :---- | :---- | :---- |
| sku | Entero(10) | Código de la categoría. Si es vacío, todas. |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación bloqueada 40- Parámetros inválidos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| sku | Entero(10) | Código de la categoría |
| :---- | :---- | :---- |
| nom | Caracter(60) | Descripción de la categoría (pt\_br) |
| no2 | Caracter(60) | Descripción de la Categoría (es) |
| ord | Entero(10) | Orden |
| par | Entero(10) | Categoría Parent |
| met | Caracter(120) | Meta description |

92. #  **Marcas del Sistema:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (92-Marcas del Sistema) |
| dat | Caracter (19) | Fecha y hora para realizar la consulta de productos alterados posteriores Formato: AAAA-MM-DD HH:MM:SS año, mes, día, hora, minuto, segundo Ej Para la fecha mínima “01/01/2018 00:00:00” → 2018-01-01 00:00:00 |
| sku | Entero(10) | Código de la categoría. Si es vacío, todas. |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---: | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |

| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación bloqueada 40- Parámetros inválidos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| :---- | :---- | :---- |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| sku | Entero(10) | Código de la marca |
| :---- | :---- | :---- |
| nom | Caracter(40) | Descripción de la marca |

93. #  **Grupos del Sistema:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (93-Grupos del Sistema) |
| dat | Caracter (19) | Fecha y hora para realizar la consulta de productos alterados posteriores Formato: AAAA-MM-DD HH:MM:SS año, mes, día, hora, minuto, segundo Ej Para la fecha mínima “01/01/2018 00:00:00” → 2018-01-01 00:00:00 |
| sku | Entero (10) | Código de la categoría. Si es vacío, todas. |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación bloqueada 40- Parámetros inválidos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| sku | Entero(10) | Código del grupo |
| :---- | :---- | :---- |
| nom | Caracter(40) | Descripción del grupo |

94. #  **Imágenes via base-64:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (94-Imágenes via base-64) |
| dat | Caracter (19) | Fecha y hora para realizar la consulta de productos alterados posteriores Formato: AAAA-MM-DD HH:MM:SS año, mes, día, hora, minuto, segundo Ej Para la fecha mínima “01/01/2018 00:00:00” → 2018-01-01 00:00:00 |
| sku | Entero (10) | Código del producto. Separados por coma si son varios. |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación bloqueada 40- Parámetros inválidos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | carácter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| Retornara un vector para cada SKU, conteniendo: |  |  |
| :---- | :---- | :---- |
| sku | Entero(10) | Código del producto |
| estatus | Entero(10) | Código del retorno para este SKU |
| cestatus | Carácter(100) | Descripción del retorno para el SKU |
| base64 | vector | Vector con todas las imágenes del SKU, en formato base64 ya formateado para exposición directa en HTML. |

98. #  **Parámetros para saldos, precios y activos:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (98-Consulta) |
| nom | Entero (1) | 1- Trae la descripción del producto 0- Sin descripción |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación bloqueada 40- Parámetros inválidos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | Caracter (100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| sku | Caracter (13) | Sku del item |
| :---- | :---- | :---- |
| sal | Entero (3) | Saldo actual |
| pre | Decimal (12,2) | Precio actual |
| atv | Entero (1) | Estado actual: 0-Inactivo 1-Activo |
| slj | Vector | Contiene los saldos separados por loja Ej: \[{“1”:150},{”3”:25}\] Loja 1 (Ciudad del Este) \=\> saldo 150 Loja 2 (Asunción) \=\> saldo 25 |
| promo | Entero (999) | Promoción Activa |
| precopro mo | Decimal (12,2) | Precio promocional |

99. **Parámetros para consulta de productos alterados:**

| cod | Entero (10) | Código del usuario |
| :---- | :---- | :---- |
| pas | Caracter (100) | Seña |
| ope | Entero (2) | Operación (99-Productos Alterados) |
| dat | Caracter (19) | Fecha y hora para realizar la consulta de productos alterados posteriores Formato: AAAA-MM-DD HH:MM:SS año, mes, día, hora, minuto, segundo Ej Para la fecha mínima “01/01/2018 00:00:00” → 2018-01-01 00:00:00 |
| mod | Caracter (1) | P – Datos del producto I – Imágenes A o cualquier otro carácter – Ambos |

Retorna un vector con las siguientes características Primer elemento: Status del proceso

| data\_sol | Caracter (19) | Momento del recibimiento de solicitación ej: 2016-12-15 08:00:00 |
| :---- | :---- | :---- |
| data\_ret | Caracter (19) | Momento del retorno ej: 2016-12-15 08:00:01 |
| estatus | Entero (3) | Ok Usuario incorrecto Seña incorrecta Operación no reconocida Error en la comunicación con el usuario Ip del solicitante no es aceptado Exceso de solicitaciones repetidas Usuario indisponible Usuario bloqueado Operación bloqueada 40- Parámetros inválidos 50- Sistema en manutención 51- Error en el SQL del servidor 61- Obligatorio el uso de SSL 99- Error indeterminado |
| cestatus | caracter(100) | Descripción del retorno |
| element | Entero (10) | Número de elementos de retorno, inclusive el encabezado |

| sku | caracter(13) | Sku del item |
| :---- | :---- | :---- |
| sta | Entero(3) | Datos alterados Imágenes alteradas Datos e imágenes alteradas |
| dpd | Carácter(19) | Fecha y hora de la alteración de los datos ex: 2016-12-15 08:00:01 |
| dig | Carácter(19) | Fecha y hora de la alteración de las imágenes ex: 2016-12-15 08:00:01 |

Ejemplo de código php:

\<?php  
$servidor \= 'https://sisfxapi.fastrax.com.py:60253/MarketPlace/estatus.php'; //url de la API  
$usuario \= '1234567'; //código de usuario  
$senha \= 'J876B3442pP3452'; //seña

/\*\*\*\*\*\*\*para consultar un cliente\*\*\*\*/

$documento="42525545"; ConsultarCliente($documento);  
/\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*/

/\*\*\*\*\*\*\*Crear un pedido\*\*\*\*\*\*\*\*\*\*\*\*\*\*/

//código del pedido en la plataforma web  
$cpedido="web-123";

//código del cliente ya catastrado en el Sistema  
$ncliente=123456;  
//Productos vendidos

$aprodutos=array();  
$aprodutos\[\]=array("11111",1); //código del producto y cantidad

$aprodutos\[\]=array("22222",4); //código del producto y cantidad  
$aprodutos\[\]=array("33333",2); //código del producto y cantidad

//observaciones en el caso de que exista  
$cobs="Entrega urgente";  
//forma de pago  
$npagamento=1;  
CriarPedido($cpedido, $ncliente, $aprodutos, $cobs, $npagamento); return;

return;

function ConsultarCliente($crg) { global $servidor;  
global $usuario; global $senha;

// inicializa el vector de consulta  
$adata \= array(  
"cod" \=\> $usuario // siempre informar

, "pas" \=\> $senha // siempre informar  
, "ope" \=\> "83"	// operación de consultar cliente  
, "docum" \=\> $crg // datos que deberán ser proporcionados

);

//inicializa el cursor

$curl \= curl\_init();  
//configuración padrón del cursor  
$aopcoes=array(  
CURLOPT\_URL \=\> $servidor, CURLOPT\_RETURNTRANSFER \=\> true, CURLOPT\_ENCODING \=\> "utf-8", CURLOPT\_MAXREDIRS \=\> 10,

CURLOPT\_TIMEOUT \=\> 30,  
CURLOPT\_HTTP\_VERSION \=\> CURL\_HTTP\_VERSION\_1\_1, CURLOPT\_SSL\_VERIFYHOST \=\> 0, CURLOPT\_SSL\_VERIFYPEER \=\> FALSE, CURLOPT\_FAILONERROR \=\> TRUE, CURLOPT\_SSLVERSION  
\=\> 4, CURLOPT\_CUSTOMREQUEST \=\> "POST",

);  
// Paso de los parámetros  
$aopcoes\[CURLOPT\_POSTFIELDS\]=$adata;

// define consulta curl\_setopt\_array($curl, $aopcoes);  
//ejecuta consulta

$resposta \= curl\_exec($curl);

//captura error si hay  
$erro \= curl\_error($curl);  
//fecha cursor curl\_close($curl);

if ($erro){  
var\_dump($err0); return;

}  
//transforma el resultado json en vector para el php  
$aretorno \= json\_decode($response); var\_dump($aretorno);

return;  
}

function CriarPedido($cpedido, $ncliente, $aprodutos, $cobs, $npagamento) { global $servidor;

global $usuario; global $senha;

// transforma el vector de productos en string  
$cprodutos \= "";

$cquantidades \= "";  
foreach ($aprodutos as $value) {

$cprodutos .= "," . $value\[0\];  
$cquantidades .= "," . $value\[1\];

}

$cprodutos \= substr($cprodutos, 1);  
$cquantidades \= substr($cquantidades, 1);

// inicializa el vector de consulta  
$adata \= array( "cod"

\=\> $usuario

, "pas" \=\> $senha  
, "ope" \=\> "13"

, "ped" \=\> $cpedido  
, "cli" \=\> $ncliente  
, "sku" \=\> $cprodutos

, "qtd" \=\> $cquantidades  
, "obs" \=\> $cobs  
, "pgt" \=\> $npagamento);

//inicializa el cursor  
$curl \= curl\_init();

//configuración padrón del cursor  
$aopcoes=array(  
CURLOPT\_URL \=\> $servidor, CURLOPT\_RETURNTRANSFER \=\> true, CURLOPT\_ENCODING \=\> "utf-8", CURLOPT\_MAXREDIRS \=\> 10,

CURLOPT\_TIMEOUT \=\> 30,  
CURLOPT\_HTTP\_VERSION \=\> CURL\_HTTP\_VERSION\_1\_1, CURLOPT\_SSL\_VERIFYHOST \=\> 0, CURLOPT\_SSL\_VERIFYPEER \=\> FALSE, CURLOPT\_FAILONERROR \=\> TRUE, CURLOPT\_SSLVERSION  
\=\> 4, CURLOPT\_CUSTOMREQUEST \=\> "POST",  
);

// Paso de los parámetros  
$aopcoes\[CURLOPT\_POSTFIELDS\]=$adata;

// define consulta curl\_setopt\_array($curl, $aopcoes);

//ejecuta consulta  
$resposta \= curl\_exec($curl);

//captura error si hay  
$erro \= curl\_error($curl);  
//fecha cursor curl\_close($curl);

if ($erro){  
var\_dump($err0); return;

}

//transforma el resultado json en vector para el php  
$aretorno \= json\_decode($response); var\_dump($aretorno);  
return;

}