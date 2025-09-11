# frozen_string_literal: true

# A single payload object that stores the payload size, sequence number, and message
#
class Payload
  attr_reader :size, :sequence_number, :message

  def initialize(size, sequence_number, message)
    @size = size
    @sequence_number = sequence_number
    @message = message
  end

  def to_s(options = {})
    return pretty_to_s unless options[:compact]

    "#{size} #{sequence_number} #{message}"
  end

  def to_hash
    {
      size: size,
      sequence_number: sequence_number,
      message: message
    }
  end

  def to_csv
    [size, sequence_number, csv_compatible_message]
  end

  private

  def pretty_to_s
    pretty_size = size.to_s.ljust(15)
    pretty_sequence_number = sequence_number.to_s.ljust(15)
    pretty_message = message.split(/\r?\n|\r\n?/).join("\n#{' ' * 32}")

    "#{pretty_size} #{pretty_sequence_number} #{pretty_message}"
  end

  # Replace newline characters with escaped versions
  def csv_compatible_message
    message.gsub('"', '\"')
           .gsub("\r", '\\r')
           .gsub("\n", '\\n')
  end
end
