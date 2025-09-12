# frozen_string_literal: true

require_relative 'payload'
require 'json'
require 'yaml'
require 'csv'

# PayloadCollection is an array wrapper with specific functionality for Payload items
#
class PayloadCollection < Array
  HEADER_MESSAGE = "#{'Message Length'.ljust(16)}#{'Sequence Number'.ljust(16)}Message\n".freeze
  CSV_HEADER = ['Message Length', 'Sequence Number', 'Message'].freeze

  def <<(item)
    raise ArgumentError, "#{item} is not a Payload" unless item.is_a?(Payload)

    super item
  end

  def order!(order_operations)
    order_operations&.each do |operation|
      order_by = operation.keys.first
      direction = operation.values.first

      order_by_size!(direction) if order_by == :size
      order_by_sequence!(direction) if order_by == :sequence
    end

    self
  end

  def order_by_size!(order = 'asc')
    sort_by!(&:size)
    reverse! if order == 'desc'
  end

  def order_by_sequence!(order = 'asc')
    sort_by!(&:sequence_number)
    reverse! if order == 'desc'
  end

  def to_output(options = {})
    case options[:output_format]
    when 'csv'
      csv_output(options)
    when 'json'
      json_output(options)
    when 'yaml'
      yaml_output
    else
      default_output(options)
    end
  end

  private

  def default_output(options)
    message = options[:compact] ? '' : HEADER_MESSAGE

    message + map do |payload|
      payload.to_s(options)
    end.join("\n")
  end

  def csv_output(options)
    csv_options = {}
    csv_options[:headers] = true unless options[:compact]

    CSV.generate do |csv|
      csv << CSV_HEADER unless options[:compact]
      each do |payload|
        csv << payload.to_csv
      end
    end
  end

  def json_output(options)
    output_hash = { payloads: map(&:to_hash) }

    return JSON.pretty_generate(output_hash) unless options[:compact]

    output_hash.to_json
  end

  def yaml_output
    to_yaml
  end
end
