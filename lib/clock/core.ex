defmodule Clock.Core do
  defstruct ~w[ampm hours minutes seconds]a

  @brightness 0x060

  def new(%{hour: hours, minute: minutes, second: seconds}) do
    %__MODULE__{
      ampm: div(hours, 12) + 1,
      hours: hours |> rem(12),
      minutes: minutes,
      seconds: seconds
    }
  end

  def to_leds(clock, format \\ :bytes) do
    [
      clock.seconds |> padded_bits,
      clock.hours |> padded_bits,
      clock.ampm |> padded_bits,
      clock.minutes |> padded_bits
    ]
    |> List.flatten()
    |> formatter(format)
  end

  defp padded_bits(number, total_length \\ 6) do
    bits = Integer.digits(number, 2)
    padding = List.duplicate(1, total_length - length(bits))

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
