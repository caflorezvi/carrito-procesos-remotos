# Carrito de compras

Este repositorio contiene el código base, escrito en Elixir, de un sistema de carrito de compras en el que los usuarios pueden agregar, eliminar, listar productos y calcular el valor total del carrito. Cada producto cuenta con un identificador, nombre, precio unitario y cantidad. Además, el sistema está diseñado para soportar múltiples usuarios mediante una arquitectura distribuida compuesta por un nodo central (servidor) y varios nodos clientes. Adicionalmente, el contenido del carrito puede almacenarse y recuperarse desde un archivo CSV.

Este ejemplo se desarrolla utilizando tres enfoques diferentes:

1. **`spawn` y `send`/`receive`**: se implementa un proceso en el nodo servidor encargado de gestionar el estado del carrito de compras utilizando `send` y `receive` para la comunicación entre procesos.
2. **Agente y `:rpc`**: se utiliza un Agente para administrar el estado del carrito de compras de manera sencilla y `:rpc` para facilitar la comunicación entre procesos distribuidos.
3. **GenServer**: se implementa un GenServer para gestionar el estado del carrito de compras, permitiendo operaciones concurrentes y un manejo más robusto del estado.

Cada enfoque cuenta con su propia carpeta y código correspondiente. Se recomienda revisar cada implementación para comprender cómo se construye un carrito de compras utilizando distintas técnicas de concurrencia y distribución en Elixir.

La explicación teórica de cada enfoque usado en este repositorio se encuentra en las siguientes guías de clase:

* [Comunicación entre procesos mediante `spawn` y `send`/`receive`](https://caflorezvi.github.io/guias-programacion3/12.nodos-dist-1.html)
* [Comunicación entre procesos mediante `:rpc` y `:global`](https://caflorezvi.github.io/guias-programacion3/12.nodos-dist-2.html)
* [OTP (GenServer y Agent)](https://caflorezvi.github.io/guias-programacion3/14.otp.html)

## Para ejecutar el código, se recomienda seguir los siguientes pasos:

1. Clonar el repositorio y navegar a la carpeta del proyecto.
2. Abrir dos terminales: una para el nodo servidor y otra para el nodo cliente.
3. En la terminal del nodo servidor, ejecutar el comando `elixir servidor.exs` para iniciar el nodo servidor.
4. En la terminal del nodo cliente, ejecutar el comando `elixir cliente.exs` para iniciar el nodo cliente. Incluso, puede abrir múltiples terminales para iniciar varios nodos clientes y probar la funcionalidad del carrito de compras con múltiples usuarios.

## Tareas adicionales

1. Haga que cada cliente que se conecte al servidor tenga un nombre único, y que el servidor pueda identificar a cada cliente por su nombre para que los productos agregados al carrito se asocien con el cliente correcto.
2. Modifique el código del cliente para que tenga un menú interactivo que permita al usuario elegir entre agregar un producto, eliminar un producto, listar los productos en el carrito o calcular el valor total del carrito. El menú debe seguir mostrándose después de cada acción hasta que el usuario decida salir.
3. Modifique lo necesario para que pruebe el funcionamiento usando dos computadores diferentes. Asegúrese de configurar correctamente la red y los nodos para que puedan comunicarse entre sí.