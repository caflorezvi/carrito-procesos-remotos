defmodule Item do
  defstruct [:id, :nombre, :cantidad, :precio_unitario]
end

defmodule Carrito do
  use Agent

  @archivo "items.csv"

  def main do
    # Se configura el nodo para habilitar la comunicación remota
    IO.puts("Servidor del carrito iniciando....")
    {:ok, _} = Node.start(:servidor@localhost, :shortnames)
    Node.set_cookie(:ejemplo)
    # Se ejecuta el Agente (proceso con un estado interno)
    {:ok, _} = start_link()
    IO.puts("El servidor se ha iniciado!")
    # Se bloquea el proceso principal para que se ejecute de forma ininterrumpida
    Process.sleep(:infinity)
  end

  def start_link do
    # El estado inicial puede ser vacío (%{}) o un mapa con items que ya están guardados en el archivo
    estado_inicial = leer_lista()
    # Se inicia el Agent con un estado inicial que será el encargado de guardar lo que los clientes envíen
    Agent.start_link(fn -> estado_inicial end, name: __MODULE__)
  end

  def agregar_item(item_nuevo) do
    Agent.update(__MODULE__, fn estado ->
      IO.puts("Carrito: Item #{item_nuevo.id} agregado!")
      # Modificar el carrito, retornar el nuevo estado
      Map.update(
        estado,
        item_nuevo.id,
        item_nuevo,
        fn item ->
          %{item | cantidad: item.cantidad + item_nuevo.cantidad}
        end
      )
    end)
  end

  def quitar_item(id) do
    Agent.update(__MODULE__, fn estado ->
      IO.puts("Carrito: Item #{id} borrado!")
      # Modificar el carrito, retornar el nuevo estado
      Map.delete(estado, id)
    end)
  end

  def calcular_total() do
    Agent.get(__MODULE__, fn estado ->
      # No modifica el estado, solo consulta su total
      Enum.sum_by(
        estado,
        fn {_id, item} -> item.cantidad * item.precio_unitario end
      )
    end)
  end

  def escribir_archivo() do
    # Recupera el estado (items guardados)
    estado = Agent.get(__MODULE__, fn estado -> estado end)
    # Crea el string para escribirlo en el archivo
    cadena = crear_texto(estado)
    File.write(@archivo, cadena)
  end

  def listar_todos() do
    Agent.get(__MODULE__, fn estado -> estado end)
  end

  def vaciar() do
    Agent.update(__MODULE__, fn _estado -> %{} end)
  end

  def detener(), do: Agent.stop(__MODULE__)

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
