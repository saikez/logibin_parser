# frozen_string_literal: true

require_relative 'lib/payload'
require_relative 'lib/payload_collection'
require 'optparse'

FORMAT_OPTIONS = %w[default csv json yaml].freeze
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

def run
  options = { output_format: 'default' }

  OptionParser.new do |parser|
    parser.banner = "Usage: ruby #{$PROGRAM_NAME} [OPTIONS] [FILES] [-]"
    parser.separator ''
    parser.separator 'DESCRIPTION'
    parser.separator SCRIPT_DESCRIPTION
    parser.separator ''
    parser.separator ''
    parser.separator 'OPTIONS'

    parser.on('-c', '--compact', 'Makes output compact to save space') do
      options[:compact] = true
    end

    parser.on(
      '-f',
      '--output-format FORMAT',
      FORMAT_OPTIONS,
      "Format of output. Valid options: #{FORMAT_OPTIONS}"
    ) do |output_format|
      options[:output_format] = output_format
    end

    parser.on('-n', '--no-stdout', 'Disable printing results to STDOUT') do
      options[:no_stdout] = true
    end

    parser.on('-o', '--output FILE', 'File to output results to') do |output_file|
      options[:output_file] = output_file
    end

    parser.on(
      '-s',
      '--order-sequence ORDER',
      ORDER_OPTIONS,
      "Order payloads by sequence number. Valid options: #{ORDER_OPTIONS.join(', ')}"
    ) do |order|
      options[:order_operations] ||= []
      options[:order_operations] << { sequence: order }
    end

    parser.on(
      '-z',
      '--order-size ORDER',
      ORDER_OPTIONS,
      "Order payloads by size. Valid options: #{ORDER_OPTIONS.join(', ')}"
    ) do |order|
      options[:order_operations] ||= []
      options[:order_operations] << { size: order }
    end

    parser.on_tail('-h', '--help', 'Show this message') do
      puts parser
      exit
    end
  end.parse!

  # Check if there are any files provided or if STDIN is available
  if ARGV.empty? && $stdin.tty?
    warn 'Error: No input files provided'
    exit 1
  end

  # Check remaining arguments are files
  ARGV.each do |filename|
    # Ignore `-` as it allows meshing arguments with piped files
    next if filename == '-'
    next if File.file? filename

    warn "Error: `#{filename}` does not exist"
    exit 2
  end

  begin
    output_file = File.new(options[:output_file], 'w') if options[:output_file]
    payloads = PayloadCollection.new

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

    payloads.order!(options[:order_operations])

    output = payloads.to_output(options)

    output_file << "#{output}\n" if options[:output_file]
    puts output unless options[:no_stdout]
  rescue Errno::EACCES
    warn "Error: Can't open file: permission denied"
  rescue IOError => e
    warn "An Error Occurred #{e.message}"
  rescue Interrupt
    exit 130
  ensure
    output_file&.close
    ARGF.close
  end
end

# Prevent running iommediately when requiring file eg. for tests
run if __FILE__ == $PROGRAM_NAME
