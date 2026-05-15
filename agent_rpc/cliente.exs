defmodule Item do
  defstruct [:id, :nombre, :cantidad, :precio_unitario]
end

defmodule Cliente do
  @nodo_servidor :servidor@localhost

  def main do
    IO.puts("Iniciando el nodo cliente....")
    {:ok, _} = Node.start(:cliente@localhost, :shortnames)
    Node.set_cookie(:ejemplo)
    IO.puts("El nodo cliente se ha iniciado!")

    # Intenta conectarse con el nodo servidor
    case Node.connect(@nodo_servidor) do
      true ->
        # Se envían algunos mensajes de prueba
        enviar_mensajes()
      false ->
        IO.puts("No se puede establecer la conexión con el servidor")
    end
  end

  def enviar_mensajes() do

    # Envía un mensaje al nodo servidor y no espera una respuesta, se envía el nombre del nodo, nombre del módulo, nombre de la función y sus argumentos
    :rpc.cast(
      @nodo_servidor,
      Carrito,
      :agregar_item,
      [%Item{id: 1, nombre: "Nintendo 3DS", cantidad: 1, precio_unitario: 4000000}]
    )

    # Envía un mensaje al nodo servidor y no espera una respuesta
    :rpc.cast(
      @nodo_servidor,
      Carrito,
      :agregar_item,
      [%Item{id: 2, nombre: "Album Panini Mundial 2026", cantidad: 1, precio_unitario: 50000}]
    )

    # Envía un mensaje al nodo servidor y no espera una respuesta
    :rpc.cast(
      @nodo_servidor,
      Carrito,
      :agregar_item,
      [%Item{id: 2, nombre: "Album Panini Mundial 2026", cantidad: 1, precio_unitario: 50000}]
    )

    # Envía un mensaje al nodo servidor y espera una respuesta
    items =
      :rpc.call(
        @nodo_servidor,
        Carrito,
        :listar_todos,
        []
      )

    IO.inspect(items)

    # Envía un mensaje al nodo servidor y espera una respuesta
    total =
      :rpc.call(
        @nodo_servidor,
        Carrito,
        :calcular_total,
        []
      )

    IO.puts("El total del carrito es #{total}")
  end
end

Cliente.main()
