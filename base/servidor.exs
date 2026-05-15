defmodule Item do
  defstruct [:id, :nombre, :cantidad, :precio_unitario]
end

defmodule Carrito do
  @archivo "items.csv"

  def main do
    # Se configura el nodo para habilitar la comunicación remota
    IO.puts("Servidor del carrito iniciando....")
    {:ok, _} = Node.start(:servidor@localhost, :shortnames)
    Node.set_cookie(:ejemplo)
    IO.puts("El servidor se ha iniciado!")
    Process.register(self(), :servidor_carrito)
    IO.puts("Esperando mensajes....")

    # Se lee el archivo para traerse los productos que tiene guardados, si no hay nada retorna un %{}
    items = leer_lista()
    
    # Se inicia el loop para recibir mensajes y responder al cliente
    loop(items)
  end

  defp loop(lista) do
    receive do
      {:agregar_item, item} ->
        IO.puts("Servidor: Nuevo item #{item.id} (#{item.nombre})")
        nueva_lista = agregar_item(lista, item)
        loop(nueva_lista)

      {:quitar_item, id} ->
        IO.puts("Servidor: Quitar item #{id}")
        nueva_lista = quitar_item(lista, id)
        loop(nueva_lista)

      {:total, pid} ->
        IO.puts("Servidor: Calcular total carrito")
        total = calcular_total(lista)
        send(pid, {:total, total})
        loop(lista)

      {:listar, nombre, pid} ->
        IO.puts("Servidor: Listar items al cliente: #{nombre}")
        send(pid, {:lista, lista})
        loop(lista)

      :guardar_carrito ->
        IO.puts("Servidor: Escribir en el archivo .csv")
        escribir_lista(lista)
        loop(lista)

      :vaciar ->
        IO.puts("Servidor: Vaciar carrito")
        loop(%{})

      :detener ->
        IO.puts("Servidor: Detener servicio")
        :ok
    end
  end

  defp agregar_item(lista, item_nuevo) do
    Map.update(
      lista,
      item_nuevo.id,
      item_nuevo,
      fn item ->
        %{item | cantidad: item.cantidad + item_nuevo.cantidad}
      end
    )
  end

  defp quitar_item(lista, id), do: Map.delete(lista, id)

  defp calcular_total(lista) do
    Enum.sum_by(lista, fn {_id, item} -> item.cantidad * item.precio_unitario end)
  end

  defp escribir_lista(lista) do
    cadena = crear_texto(lista)
    File.write(@archivo, cadena)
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
