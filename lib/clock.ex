defmodule Clock do
  @moduledoc """
  Documentation for `Clock`.
  """

  @leds [0..5, 8..11, 16..23] |> Enum.map(&Enum.to_list/1) |> List.flatten()

  def open(), do: elem(Circuits.SPI.open("spidev0.0"), 1)

  def on_led(brightness \\ 0xF), do: <<brightness::12>>

  def off_leds(0), do: <<>>
  def off_leds(n), do: <<0::n*12>>

  def enable_led(n, brightness \\ 0xF),
    do: <<off_leds(24 - n - 1)::bitstring, on_led(brightness)::bitstring, off_leds(n)::bitstring>>

  def send_bits(spi, bits), do: Circuits.SPI.transfer(spi, bits)

  def cycle(duration \\ 1000, brightness \\ 0xF, leds \\ @leds, spi \\ nil) do
    spi = spi || open()

    {[led | tail], brightness} =
      case leds do
        [] ->
          {@leds, rem(brightness + 5, 0xFFF)}

        _ ->
          {leds, brightness}
      end

    inspect({led, brightness})

    send_bits(spi, enable_led(led, brightness))
    Process.sleep(duration)
    cycle(duration, brightness, tail, spi)
  end
end
