begin
  file = File.open('examples/logi.bin', 'rb')

  puts "Message Length\tSequence Number\tMessage"

  loop do
    payload_size = file.read(4)&.unpack1('V') # https://www.apidock.com/ruby/String/unpack
    sequence_number = file.read(4)&.unpack1('V') # Get next 4 bytes as Int32(Little Endian)

    exit unless payload_size && sequence_number

    unformatted_message = file.read(payload_size) # Get next X byes where X is message_length
    # Make multiline messages look nice
    message = unformatted_message&.split(/\r?\n|\r\n?/)&.join("\r\n\t\t\t\t")

    puts "#{payload_size}\t\t#{sequence_number}\t\t#{message}"
  end
rescue IOError => e
  puts "An Error Occurred #{e.message}"
ensure
  file&.close
end
