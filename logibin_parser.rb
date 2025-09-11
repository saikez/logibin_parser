# frozen_string_literal: true

require_relative 'lib/payload'
require 'optparse'

ORDER_OPTIONS = %w[asc desc].freeze
SCRIPT_DESCRIPTION = <<~DESCRIPTION.freeze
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

options = {}

OptionParser.new do |parser|
  parser.banner = "Usage: ruby #{$PROGRAM_NAME} [OPTIONS] [FILES] [-]"
  parser.separator ''
  parser.separator 'DESCRIPTION'
  parser.separator SCRIPT_DESCRIPTION
  parser.separator ''
  parser.separator ''
  parser.separator 'OPTIONS'

  parser.on('-o', '--output FILE', 'File to output results to') do |output_file|
    options[:output_file] = output_file
  end

  parser.on('-n', '--no-stdout', 'Disable printing results to STDOUT') do
    options[:no_stdout] = true
  end

  parser.on('-c', '--compact', 'Makes output compact to save space') do
    options[:compact] = true
  end

  parser.on(
    '-s',
    '--order-sequence ORDER',
    ORDER_OPTIONS,
    "Order payloads by sequence number. Valid options: #{ORDER_OPTIONS.join(', ')}"
  ) do |order|
    options[:order_first] ||= 'sequence'
    options[:order_sequence] = order
  end

  parser.on(
    '-z',
    '--order-size ORDER',
    ORDER_OPTIONS,
    "Order payloads by size. Valid options: #{ORDER_OPTIONS.join(', ')}"
  ) do |order|
    options[:order_first] ||= 'size'
    options[:order_size] = order
  end

  parser.on_tail('-h', '--help', 'Show this message') do
    puts parser
    exit
  end
end.parse!

# Check remaining arguments are files
ARGV.each do |filename|
  # Ignore `-` as it allows meshing arguments with piped files
  next if filename == '-'
  next if File.file? filename

  warn "Error: `#{filename}` does not exist"
  exit 1
end

def order_size(payloads, options = {})
  return payloads unless options[:order_size]

  payloads.sort_by!(&:size)
  payloads.reverse! if options[:order_size] == 'desc'
end

def order_sequence(payloads, options = {})
  return payloads unless options[:order_sequence]

  payloads.sort_by!(&:sequence_number)
  payloads.reverse! if options[:order_sequence] == 'desc'
end

begin
  output_file = File.new(options[:output_file], 'w') if options[:output_file]
  payloads = []

  loop do
    # Get first 4 bytes as Int32(Little Endian) or nil if empty
    payload_size = Integer(ARGF.read(4)&.unpack1('V'), exception: false)
    # Get next 4 bytes as Int32(Little Endian) or nil if empty
    sequence_number = Integer(ARGF.read(4)&.unpack1('V'), exception: false)

    break unless payload_size && sequence_number

    message = ARGF.read(payload_size) # Get next X byes where X is message_length
    payloads << Payload.new(payload_size, sequence_number, message)
  end

  exit if payloads.empty?

  unless options[:compact]
    header_message = Payload::HEADER_MESSAGE
    output_file << "#{header_message}\n" if options[:output_file]
    puts header_message unless options[:no_stdout]
  end

  if options[:order_first]
    if options[:order_first] == 'size'
      order_size(payloads, options)
      order_sequence(payloads, options)
    elsif options[:order_first] == 'sequence'
      order_sequence(payloads, options)
      order_size(payloads, options)
    end
  end

  payloads.each do |payload|
    output = payload.to_s(options)

    output_file << "#{output}\n" if options[:output_file]
    puts output unless options[:no_stdout]
  end
rescue Errno::EACCES
  warn "Error: Can't open file: permission denied"
rescue IOError => e
  puts "An Error Occurred #{e.message}"
rescue Interrupt
  exit 130
ensure
  output_file&.close
  ARGF.close
end
