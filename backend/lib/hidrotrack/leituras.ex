defmodule Hidrotrack.Leituras do
  import Ecto.Query
  alias Hidrotrack.Repo
  alias Hidrotrack.Leituras.Leitura
  alias Hidrotrack.Tarifas

  def registrar_leitura(attrs) do
    anterior = leitura_mais_recente()

    consumo =
      case anterior do
        nil -> nil
        prev -> Decimal.sub(attrs[:valor_m3] || attrs["valor_m3"], prev.valor_m3)
      end

    alerta =
      case consumo do
        nil -> false
        c -> calcular_alerta(c)
      end

    attrs_completos =
      attrs
      |> Map.put(:consumo_m3, consumo)
      |> Map.put(:alerta, alerta)

    result =
      %Leitura{}
      |> Leitura.changeset(attrs_completos)
      |> Repo.insert()

    case result do
      {:ok, leitura} ->
        estimativa = calcular_estimativa_mes()
        {:ok, %{leitura: leitura, estimativa_mes: estimativa}}

      error ->
        error
    end
  end

  def leitura_hoje do
    hoje = Date.utc_today()

    Repo.one(
      from l in Leitura,
        where: fragment("DATE(?)", l.inserido_em) == ^hoje,
        order_by: [desc: l.inserido_em],
        limit: 1
    )
  end

  def leituras_por_periodo(from_date, to_date) do
    from_dt = DateTime.new!(from_date, ~T[00:00:00], "Etc/UTC")
    to_dt = DateTime.new!(to_date, ~T[23:59:59], "Etc/UTC")

    leituras =
      Repo.all(
        from l in Leitura,
          where: l.inserido_em >= ^from_dt and l.inserido_em <= ^to_dt,
          order_by: [asc: l.inserido_em]
      )

    sumario = calcular_sumario(leituras, from_date, to_date)
    {leituras, sumario}
  end

  def historico(limit \\ 10) do
    limit = min(limit, 100)

    Repo.all(
      from l in Leitura,
        order_by: [desc: l.inserido_em],
        limit: ^limit
    )
  end

  def calcular_alerta(consumo) do
    media =
      Repo.one(
        from l in Leitura,
          where:
            l.inserido_em >= ^DateTime.add(DateTime.utc_now(), -7, :day) and
              not is_nil(l.consumo_m3),
          select: avg(l.consumo_m3)
      )

    case media do
      nil -> false
      m -> Decimal.compare(consumo, Decimal.mult(m, Decimal.new(2))) == :gt
    end
  end

  defp leitura_mais_recente do
    Repo.one(
      from l in Leitura,
        order_by: [desc: l.inserido_em],
        limit: 1
    )
  end

  defp calcular_estimativa_mes do
    inicio_mes = Date.beginning_of_month(Date.utc_today())
    inicio_mes_dt = DateTime.new!(inicio_mes, ~T[00:00:00], "Etc/UTC")

    leituras_mes =
      Repo.all(
        from l in Leitura,
          where: l.inserido_em >= ^inicio_mes_dt and not is_nil(l.consumo_m3),
          select: l.consumo_m3
      )

    consumo_acumulado =
      leituras_mes
      |> Enum.reduce(Decimal.new(0), &Decimal.add/2)

    tarifa = Tarifas.tarifa_vigente_em(Date.utc_today())

    valor_reais =
      case tarifa do
        nil -> nil
        t -> Decimal.mult(consumo_acumulado, t.preco_por_m3) |> Decimal.round(2)
      end

    %{
      consumo_acumulado_m3: consumo_acumulado,
      valor_reais: valor_reais,
      tarifa_utilizada: tarifa && tarifa.preco_por_m3
    }
  end

  defp calcular_sumario(leituras, _from_date, _to_date) do
    com_consumo = Enum.filter(leituras, & &1.consumo_m3)

    total =
      com_consumo
      |> Enum.map(& &1.consumo_m3)
      |> Enum.reduce(Decimal.new(0), &Decimal.add/2)

    media =
      case length(com_consumo) do
        0 ->
          Decimal.new(0)

        n ->
          Decimal.div(total, Decimal.new(n)) |> Decimal.round(3)
      end

    {dia_maior, maior_consumo} =
      case com_consumo do
        [] ->
          {nil, nil}

        _ ->
          max_l = Enum.max_by(com_consumo, & &1.consumo_m3, Decimal)
          {DateTime.to_date(max_l.inserido_em), max_l.consumo_m3}
      end

    tarifa = Tarifas.tarifa_vigente_em(Date.utc_today())

    estimativa =
      case tarifa do
        nil -> nil
        t -> Decimal.mult(total, t.preco_por_m3) |> Decimal.round(2)
      end

    %{
      total_m3: total,
      media_diaria_m3: media,
      dia_maior_consumo: dia_maior,
      maior_consumo_m3: maior_consumo,
      estimativa_reais: estimativa
    }
  end
end
