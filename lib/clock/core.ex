defmodule Clock.Core do
  defstruct ~w[ampm hours minutes seconds]a

  @brightness 0x060

  def new(%{hour: hours, minute: minutes, second: seconds}) do
    %__MODULE__{
      ampm: div(hours, 12) + 1,
      hours: to_hour_12(hours),
      minutes: minutes,
      seconds: seconds
    }
  end

  def to_leds(clock, format \\ :bytes) do
    [
      clock.seconds |> padded_bits,
      clock.hours |> padded_bits,
      clock.ampm |> padded_bits,
      clock.minutes |> padded_bits |> Enum.reverse()
    ]
    |> List.flatten()
    |> formatter(format)
  end

  defp to_hour_12(h) when h in [0, 12], do: 12
  defp to_hour_12(h), do: rem(h, 12)

  defp padded_bits(number, total_length \\ 6) do
    bits = Integer.digits(number, 2)
    padding = List.duplicate(0, total_length - length(bits))

    padding ++ bits
  end

  defp formatter(list, :none), do: list
  defp formatter(list, :bytes), do: to_bytes(list)
  defp formatter(list, :pretty), do: pretty(list)

  defp to_bytes(list) do
    for bit <- Enum.reverse(list), into: <<>>, do: to_byte(bit)
  end

  defp to_byte(0), do: <<0::12>>
  defp to_byte(_), do: <<@brightness::12>>

  defp to_pretty_byte(0), do: "-"
  defp to_pretty_byte(_), do: "*"

  defp pretty(list) do
    list
    |> Enum.chunk_every(6)
    |> Enum.map(fn chunk ->
      for bit <- chunk, into: "", do: to_pretty_byte(bit)
    end)
    |> Enum.join(":")
  end
end
