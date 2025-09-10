# frozen_string_literal: true

require 'optparse'

SCRIPT_DESCRIPTION = <<~DESCRIPTION
  This script is designed to read a binary file or IOStream and interpret messages
  from it following a predetermined specification.

  The following specification is used:
  First 4 bytes are an Inte32LE that dictates the PAYLOAD_SIZE in bytes.
  Next 4 bytes are an Int32LE that tells us the SEQUENCE_NUMBER of the MESSAGE.
  Next X bytes are a String MESSAGE, where X is the PAYLOAD_SIZE.

  The input is read following this specification until an EOF is reached. If EOF
  is reached before the message portion of the specification, the message length
  and sequence number are discarded. Otherwise the message is printed until EOF.

  Multiple files can be read together in order that they're provided, and the
  STDIN IOStream can be read alongside files by specifying '-' as an argument.
  eg. `ruby #{$PROGRAM_NAME} file_1 file_2 -`
DESCRIPTION

OptionParser.new do |parser|
  parser.banner = "Usage: ruby #{$PROGRAM_NAME} [OPTIONS] [FILES] [-]"
  parser.separator ''
  parser.separator 'DESCRIPTION'
  parser.separator SCRIPT_DESCRIPTION
  parser.separator ''
  parser.separator ''
  parser.separator 'OPTIONS'

  parser.on_tail('-h', '--help', 'Show this message') do
    puts parser
    exit
  end
end.parse!

# Check remaining arguments are files
ARGV.each do |filename|
  # Ignore `-` as it allows meshing arguments with piped files
  next if filename == '-'

  unless File.file? filename
    $stderr.puts "Error: `#{filename}` does not exist"

    exit 1
  end
end

begin
  puts "Message Length\tSequence Number\tMessage"

  loop do
    # Get first 4 bytes as Int32(Little Endian) or nil if empty
    payload_size = Integer(ARGF.read(4)&.unpack1('V'), exception: false)
    # Get next 4 bytes as Int32(Little Endian) or nil if empty
    sequence_number = Integer(ARGF.read(4)&.unpack1('V'), exception: false)

    exit unless payload_size && sequence_number

    unformatted_message = ARGF.read(payload_size) # Get next X byes where X is message_length
    # Make multiline messages look nice
    message = unformatted_message&.split(/\r?\n|\r\n?/)&.join("\r\n\t\t\t\t")

    puts "#{payload_size}\t\t#{sequence_number}\t\t#{message}"
  end
rescue Errno::EACCES
  $stderr.puts "Error: Can't open file: permission denied"
rescue IOError => e
  puts "An Error Occurred #{e.message}"
rescue Interrupt
  exit 130
ensure
  ARGF.close
end
