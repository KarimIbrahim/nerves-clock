defmodule Clock.Adapter.Target do
  defstruct [:old_bytes, :time, :spi]

  alias Clock.Core
  alias Circuits.SPI

  @interval 50
  @steps 1 / @interval

  def open(bus, time) do
    # :timer.send_interval(1_000, :tick)
    :timer.send_interval(@interval, :tick)

    bus = bus || hd(SPI.bus_names())

    {:ok, spi} = SPI.open(bus)

    %__MODULE__{old_bytes: time |> Core.new() |> Core.to_leds(:bytes), time: time, spi: spi}
  end

  def show(adapter, time) do
    adapter
    |> Map.put(:time, time)
    |> transfer()
  end

  defp transfer(adapter) do
    bytes = adapter.time |> Core.new() |> Core.to_leds(:bytes)
    bytes = interpolate_bytes(adapter.old_bytes, bytes, @steps)
    Map.put(adapter, :old_bytes, bytes)
    SPI.transfer(adapter.spi, bytes)
    adapter
  end

  defp interpolate_bytes(from, to, steps, result \\ <<>>)
  defp interpolate_bytes(<<>>, <<>>, _steps, result), do: result

  defp interpolate_bytes(
         <<from::12, from_bin::binary>>,
         <<to::12, to_bin::binary>>,
         steps,
         result
       ) do
    diff = to - from
    inc = diff / steps
    new_bin = from + inc

    new_bin =
      cond do
        new_bin < 0 -> 0
        new_bin > 0x60 -> 0x60
        true -> new_bin
      end

    interpolate_bytes(from_bin, to_bin, steps, <<new_bin::12, result::bitstring>>)
  end
end
