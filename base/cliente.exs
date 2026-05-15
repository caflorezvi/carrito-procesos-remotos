defmodule Item do
  defstruct [:id, :nombre, :cantidad, :precio_unitario]
end

defmodule Cliente do
  @nodo_servidor :servidor@localhost
  @servidor {:servidor_carrito, :servidor@localhost}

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
    
    # Envía algunos mensajes al servidor para que guarde algunos items
    send(@servidor, {:agregar_item, %Item{id: 1, nombre: "Nintendo 3DS", cantidad: 1, precio_unitario: 4_000_000}})
    send(@servidor, {:agregar_item, %Item{id: 2, nombre: "Album Panini Mundial 2026", cantidad: 1, precio_unitario: 50000}})
    send(@servidor, {:agregar_item, %Item{id: 2, nombre: "Album Panini Mundial 2026", cantidad: 1, precio_unitario: 50000}})

    #Pide listar todos los items que tiene el servidor
    send(@servidor, {:listar, "Carlos", self()} )

    receive do
      {:lista, lista} -> IO.inspect(lista)
    end

    #Pide calcular el valor total del carrito que tiene el servidor
    send(@servidor, {:total, self()} )

    receive do
      {:total, valor} -> IO.puts("El valor total actual del carrito es $#{valor}")
    end

  end
end

Cliente.main()
