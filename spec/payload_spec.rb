# frozen_string_literal: true

require 'rspec'
require_relative '../lib/payload'

RSpec.describe Payload do
  let(:payload) { Payload.new(27, 0, 'Hello, welcome to Logitech!') }

  it 'initializes with correct attributes' do
    expect(payload.size).to eq(27)
    expect(payload.sequence_number).to eq(0)
    expect(payload.message).to eq('Hello, welcome to Logitech!')
  end

  it 'generates a string representation' do
    expect(payload.to_s).to match('Hello, welcome to Logitech!')
  end

  it 'generates a hash representation' do
    expect(payload.to_hash).to eq({ size: 27, sequence_number: 0, message: 'Hello, welcome to Logitech!' })
  end

  it 'generates a CSV-compatible array' do
    expect(payload.to_csv).to eq([27, 0, 'Hello, welcome to Logitech!'])
  end

  context 'when message contains special characters' do
    let(:payload_with_special_chars) { Payload.new(8, 1, 'Hello "World"\nNew Line') }

    it 'escapes double quotes in CSV output' do
      expect(payload_with_special_chars.to_csv).to eq([8, 1, 'Hello \"World\"\\nNew Line'])
    end
  end

  context 'when message contains newlines' do
    let(:payload_with_newlines) { Payload.new(8, 1, "Hello\nWorld") }

    it 'formats the message correctly in pretty output' do
      expect(payload_with_newlines.to_s).to match(
        "8               1               Hello\n                                World"
      )
    end
  end
end
