# frozen_string_literal: true

require 'rspec'
require_relative '../lib/payload_collection'
require_relative '../lib/payload'

RSpec.describe PayloadCollection do
  let(:payload1) { Payload.new(27, 0, 'Hello, welcome to Logitech!') }
  let(:payload2) do
    Payload.new(
      101,
      1,
      'Open and Ourselves\nHungry but Humble\nCollaborate but Challenge\nDecide and Do\nEquality and Environment'
    )
  end
  let(:collection) { PayloadCollection.new }

  it 'adds a payload to the collection' do
    collection << payload1
    expect(collection.size).to eq(1)
    expect(collection.first).to eq(payload1)
  end

  it 'raises an error when adding a non-Payload object' do
    expect { collection << 'not a payload' }.to raise_error(ArgumentError)
  end

  context 'when ordering payloads' do
    it 'orders payloads by size' do
      collection << payload2
      collection << payload1
      collection.order_by_size!('asc')
      expect(collection.first).to eq(payload1)
    end

    it 'can order payloads in descending size' do
      collection << payload1
      collection << payload2
      collection.order_by_size!('desc')
      expect(collection.first).to eq(payload2)
    end

    it 'orders payloads by sequence number' do
      collection << payload2
      collection << payload1
      collection.order_by_sequence!('asc')
      expect(collection.first).to eq(payload1)
    end

    it 'can order payloads by descending sequence number' do
      collection << payload1
      collection << payload2
      collection.order_by_sequence!('desc')
      expect(collection.first).to eq(payload2)
    end
  end

  it 'generates default output' do
    collection << payload1
    output = collection.to_output
    expect(output).to include('Message Length')
    expect(output).to include('Hello, welcome to Logitech!')
  end

  it 'generates default output without header' do
    collection << payload1
    output = collection.to_output(compact: true)
    expect(output).to_not include('Message Length')
    expect(output).to include('Hello, welcome to Logitech!')
  end

  it 'generates CSV output' do
    collection << payload2
    output = collection.to_output(output_format: 'csv')
    expect(output).to include('Message Length,Sequence Number,Message')
    expect(output).to include('101,1,Open and Ourselves\nHungry but Humble\nCollaborate but Challenge\nDecide and Do\nEquality and Environment')
  end

  it 'generates CSV output without headers' do
    collection << payload2
    output = collection.to_output(output_format: 'csv', compact: true)
    expect(output).to_not include('Message Length,Sequence Number,Message')
    expect(output).to include('101,1,Open and Ourselves\nHungry but Humble\nCollaborate but Challenge\nDecide and Do\nEquality and Environment')
  end

  it 'generates JSON output' do
    collection << payload1
    output = collection.to_output(output_format: 'json')
    expect(output).to match(
      <<~JSON_MATCH.gsub(/^\s+\|/, '')
        |{
        |  "payloads": [
        |    {
        |      "size": 27,
        |      "sequence_number": 0,
        |      "message": "Hello, welcome to Logitech!"
        |    }
        |  ]
        |}
      JSON_MATCH
    )
  end

  it 'generates compact JSON output' do
    collection << payload1
    output = collection.to_output(output_format: 'json', compact: true)
    expect(output).to include('{"payloads":[{"size":27,"sequence_number":0,"message":"Hello, welcome to Logitech!"}]}')
  end

  it 'generates YAML output' do
    collection << payload1
    output = collection.to_output(output_format: 'yaml')
    expect(output).to match(
      <<~YAML_MATCH.gsub(/^\s+\|/, '')
        |--- !ruby/array:PayloadCollection
        |- !ruby/object:Payload
        |  size: 27
        |  sequence_number: 0
        |  message: Hello, welcome to Logitech!
      YAML_MATCH
    )
  end
end
