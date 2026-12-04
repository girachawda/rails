# frozen_string_literal: true

class String
  # Strips indentation in heredocs.
  #
  # Note that since Ruby 2.3, heredocs can directly created with their indentation stripped
  # by using the `<<~` syntax instead of `<<-`.
  # Hence the strip_heredoc method is rarely useful nowadays.
  #
  # For example in
  #
  # ```
  # if options[:usage]
  #   puts <<-USAGE.strip_heredoc
  #     This command does such and such.
  #
  #     Supported options are:
  #       -h         This message
  #       ...
  #   USAGE
  # end
  # ```
  #
  # the user would see the usage message aligned against the left margin.
  #
  # Technically, it looks for the least indented non-empty line
  # in the whole string, and removes that amount of leading whitespace.
  #: () -> String
  def strip_heredoc
    # No line is indented, so there is nothing to strip. This also raises
    # for strings that regular expressions can't match, like those with
    # invalid byte sequences, before the bytes are read below.
    return frozen? ? self : dup if empty? || !match?(/^[ \t]/)

    min_indent_len = nil
    lines = self.lines

    lines.each do |line|
      indent_len = 0
      indent_len += 1 while (byte = line.getbyte(indent_len)) == 32 || byte == 9 # " " or "\t"

      next if byte.nil? || byte == 10 || byte == 13 # "\n" or "\r"

      min_indent_len = indent_len if indent_len < (min_indent_len || Float::INFINITY)
    end


    if min_indent_len.nil? || min_indent_len.zero?
      return frozen? ? self : dup
    end

    lines.each do |line|
      line[0, min_indent_len] = "" unless line == "\n"
    end

    result = lines.join

    result.freeze if frozen?
    result
  end
end
