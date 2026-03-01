defmodule Rechner do
  @line_width 24

  @header_template [
    ".-=-=-=-=-=--=-=-=-=-=-.",
    "|   JONAS   BONQUIZ!   |",
    "| Bons. Quizzes. Bons. |",
    "'-=-=-=-=-=--=-=-=-=-=-'"
  ]

  @paper_feed "\n\n\n\n\n"

  def generate_problem() do
    case Enum.random([:add, :sub]) do
      :add ->
        a = Enum.random(0..20)
        b = Enum.random(0..(20 - a))
        {:add, a, b, a + b}

      :sub ->
        a = Enum.random(0..20)
        b = Enum.random(0..a)
        {:sub, a, b, a - b}
    end
  end

  def problem_string({:add, a, b, _}), do: "#{a} + #{b} = ?"
  def problem_string({:sub, a, b, _}), do: "#{a} - #{b} = ?"

  def format_problem_page(problem) do
    lines =
      [fit_line("")]
      |> Kernel.++(Enum.map(@header_template, &fit_line/1))
      |> Kernel.++([fit_line(""), center_line(problem_string(problem))])

    Enum.join(lines, "\n") <> @paper_feed
  end

  def format_feedback_page(true, _problem) do
    lines =
      Enum.map(
        [
          "  \\(^o^)/  ",
          "  (   )  ",
          "  /|   |\\  ",
          "",
          "** RICHTIG! **",
          "Super gemacht!",
          "Weiter so!!!"
        ],
        &fit_line/1
      )

    Enum.join(lines, "\n") <> @paper_feed
  end

  def format_feedback_page(false, {_, _, _, answer}) do
    top =
      Enum.map(
        [
          " +-(x_x)-+ ",
          "  (   )  ",
          "  /|   |\\  ",
          "",
          "** FALSCH! **"
        ],
        &fit_line/1
      )

    bottom = [center_line("Richtig: #{answer}"), fit_line("")]
    Enum.join(top ++ bottom, "\n") <> @paper_feed
  end

  defp fit_line(line) do
    line |> String.replace("\r", "") |> String.slice(0, @line_width) |> pad_right(@line_width)
  end

  defp pad_right(s, w) do
    len = String.length(s)
    if len >= w, do: s, else: s <> String.duplicate(" ", w - len)
  end

  defp center_line(s) do
    fit_line(String.pad_leading(s, div(@line_width + String.length(s), 2)))
  end
end
