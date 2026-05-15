defmodule Item do
  defstruct [:id, :nombre, :cantidad, :precio_unitario]
end

defmodule Cliente do
  @nodo_servidor :servidor@localhost

  def main do
    # Se configura el nodo para habilitar la comunicación remota
    IO.puts("Iniciando el nodo cliente....")
    {:ok, _} = Node.start(:cliente@localhost, :shortnames)
    Node.set_cookie(:ejemplo)
    IO.puts("El nodo cliente se ha iniciado!")

    #Intenta conectarse al nodo servidor
    case Node.connect(@nodo_servidor) do
      true ->
        enviar_mensajes()
      false ->
        IO.puts("No se puede establecer la conexión con el servidor")
    end
  end

  def enviar_mensajes() do

    # Envía un mensaje al nodo servidor y no espera una respuesta. Se debe usar el nombre del módulo (Carrito) y el nombre del nodo (@nodo_servidor)
    GenServer.cast(
      {Carrito, @nodo_servidor},
      { :agregar_item, %Item{id: 1, nombre: "Nintendo 3DS", cantidad: 1, precio_unitario: 4_000_000} }
    )

    # Envía un mensaje al nodo servidor y no espera una respuesta
    GenServer.cast(
      {Carrito, @nodo_servidor},
      { :agregar_item, %Item{id: 2, nombre: "Album Panini Mundial 2026", cantidad: 1, precio_unitario: 50000} }
    )

    # Envía un mensaje al nodo servidor y no espera una respuesta
    GenServer.cast(
      {Carrito, @nodo_servidor},
      { :agregar_item, %Item{id: 2, nombre: "Album Panini Mundial 2026", cantidad: 1, precio_unitario: 50000} }
    )

    # Envía un mensaje al nodo servidor y espera una respuesta
    lista =
      GenServer.call(
        {Carrito, @nodo_servidor},
        :listar_todos
      )

    IO.inspect(lista)

    # Envía un mensaje al nodo servidor y espera una respuesta
    total =
      GenServer.call(
        {Carrito, @nodo_servidor},
        :total
      )

    IO.puts("El total del carrito es #{total}")
  end
end

Cliente.main()
