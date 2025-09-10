# frozen_string_literal: true

begin
  puts "Message Length\tSequence Number\tMessage"

  loop do
    # https://www.apidock.com/ruby/String/unpack
    payload_size = Integer(ARGF.read(4)&.unpack1('V'), exception: false)
    # Get next 4 bytes as Int32(Little Endian)
    sequence_number = Integer(ARGF.read(4)&.unpack1('V'), exception: false)

    exit unless payload_size && sequence_number

    unformatted_message = ARGF.read(payload_size) # Get next X byes where X is message_length
    # Make multiline messages look nice
    message = unformatted_message&.split(/\r?\n|\r\n?/)&.join("\r\n\t\t\t\t")

    puts "#{payload_size}\t\t#{sequence_number}\t\t#{message}"
  end
rescue IOError => e
  puts "An Error Occurred #{e.message}"
rescue Interrupt
  exit 130
ensure
  ARGF.close
end
