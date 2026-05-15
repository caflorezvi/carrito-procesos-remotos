defmodule Item do
  defstruct [:id, :nombre, :cantidad, :precio_unitario]
end

defmodule Carrito do
  use GenServer

  @archivo "items.csv"

  def main do
    # Se configura el nodo para habilitar la comunicación remota
    IO.puts("Servidor del carrito iniciando....")
    {:ok, _} = Node.start(:servidor@localhost, :shortnames)
    Node.set_cookie(:ejemplo)
    # Se ejecuta el GenServer (proceso con un estado interno)
    {:ok, _} = start_link()
    IO.puts("El servidor se ha iniciado!")
    # Se bloquea el proceso principal para que se ejecute de forma ininterrumpida
    Process.sleep(:infinity)
  end

  def start_link() do
    GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  end

  @impl true
  def init(_args) do
    # El estado inicial puede ser vacío (%{}) o un mapa con items que ya están guardados en el archivo
    estado_inicial = leer_lista()
    # Se retorna el estado inicial del GenServer
    {:ok, estado_inicial}
  end

  @impl true
  def handle_cast({:agregar_item, item_nuevo}, estado) do
    IO.puts("Carrito: Item #{item_nuevo.id} agregado!")
    # Actualiza el mapa, cambia el estado del GenServer
    nuevo_estado =
      Map.update(
        estado,
        item_nuevo.id,
        item_nuevo,
        fn item ->
          %{item | cantidad: item.cantidad + item_nuevo.cantidad}
        end
      )

    {:noreply, nuevo_estado}
  end

  @impl true
  def handle_cast({:quitar_item, id}, estado) do
    IO.puts("Carrito: Item #{id} quitado!")
    # Actualiza el mapa, cambia el estado del GenServer
    nuevo_estado = Map.delete(estado, id)
    {:noreply, nuevo_estado}
  end

  @impl true
  def handle_cast(:vaciar, _estado) do
    # Modifica el estado del GenSever, borra todo lo que tenía guardado
    {:noreply, %{}}
  end

  @impl true
  def handle_cast(:guardar_carrito, estado) do
    # Solo escribe en el archivo, no cambia el estado del GenServer
    cadena = crear_texto(estado)
    File.write(@archivo, cadena)
    {:noreply, estado}
  end

  @impl true
  def handle_cast(:detener, _estado) do
    GenServer.stop()
  end

  @impl true
  def handle_call(:total, _from, estado) do
    # Solo consulta, no modifica el estado del GenServer
    total =
      Enum.sum_by(
        estado,
        fn {_id, item} -> item.cantidad * item.precio_unitario end
      )
    {:reply, total, estado}
  end

  @impl true
  def handle_call(:listar_todos, _from, estado) do
    # Solo consulta, devuelve el estado del GenServer que es el mapa de items
    {:reply, estado, estado}
  end

  defp crear_texto(lista) do
    encabezado = "id,nombre,cantidad,precio_unitario"

    items =
      Enum.map_join(lista, "\n", fn {id, item} ->
        "#{id},#{item.nombre},#{item.cantidad},#{item.precio_unitario}"
      end)

    "#{encabezado}\n#{items}"
  end

  defp leer_lista() do
    case File.exists?(@archivo) do
      true ->
        File.stream!(@archivo)
        |> Stream.drop(1)
        |> Enum.reduce(%{}, fn linea, acc ->
          [id, nombre, cantidad, precio_unitario] =
            linea
            |> String.trim()
            |> String.split(",")

          item = %Item{
            id: String.to_integer(id),
            nombre: nombre,
            cantidad: String.to_integer(cantidad),
            precio_unitario: String.to_integer(precio_unitario)
          }

          Map.put(acc, item.id, item)
        end)

      false ->
        %{}
    end
  end
end

Carrito.main()
