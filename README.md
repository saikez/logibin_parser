# LogiBin Parser
## Overview

LogiBin Parser is a command-line Ruby application designed to read binary files and interpret messages based on a predetermined specification. The application extracts payloads from the binary data, which includes a size, sequence number, and message. It supports multiple output formats, including CSV, JSON, YAML, and a default text format.

## Features

    Parses binary files according to a specified format.
    Supports multiple output formats: default, CSV, JSON, and YAML.
    Allows for ordering of payloads by size or sequence number.
    Can read from standard input (STDIN) as well as from files.

## Installation

To run LogiBin Parser, you need to have Ruby installed on your system. We recommend using RVM (Ruby Version Manager) for managing Ruby installations. Below are the instructions for installing Ruby using RVM on different operating systems.

### Installing Ruby with RVM
#### Linux and macOS

1. Install RVM;
  Open your terminal and run the following command to install RVM:

```bash
\curl -sSL https://get.rvm.io | bash -s stable
```

2. Load RVM;
  After installation, load RVM into your shell session:

```bash
source ~/.rvm/scripts/rvm
```

3. Install Ruby;
  You can now install the latest stable version of Ruby:

```bash
rvm install ruby
```

4. Set Default Ruby Version (optional);
  To set the installed Ruby version as the default, run:

```bash
rvm use ruby --default
```

#### Windows

Install RVM for Windows:
> [!warning]
> RVM is not natively supported on Windows!

To use LogiBin Parser on windows, you can use the Windows Subsystem for Linux (WSL) to run a Linux environment. Follow the instructions to install WSL from the [Microsoft documentation](https://learn.microsoft.com/en-us/windows/wsl/install).

Follow Linux Instructions:
Once WSL is set up, open your WSL terminal and follow the Linux instructions above to install RVM and Ruby.

## Clone the Repository

After installing Ruby, clone the LogiBin Parser repository:

```bash
git clone https://github.com/saikez/logibin_parser.git
cd logibin_parser
```

Install Dependencies

LogiBin Parser uses a small handful of open source plugins called gems. Ruby is packaged with an application called `Bundler` which helps manage these dependancies. Install the required dependancies using `Bundler`:

```bash
bundle install
```

## Usage

To use LogiBin Parser, run the following command in your terminal:

```bash
ruby logibin_parser.rb [OPTIONS] [FILES] [-]
```

Options

    -c, --compact: Makes output compact to save space.
    -f, --output-format FORMAT: Specify the format of output. Valid options: default, csv, json, yaml.
    -n, --no-stdout: Disable printing results to standard output.
    -o, --output FILE: Specify a file to output results to.
    -s, --order-sequence ORDER: Order payloads by sequence number. Valid options: asc, desc.
    -z, --order-size ORDER: Order payloads by size. Valid options: asc, desc.
    -h, --help: Show help message.

## Example Usage

To parse a binary file named data.bin and output the results in CSV format:

```bash
ruby logibin_parser.rb -f csv data.bin
```

To read from standard input:

```bash
cat data.bin | ruby logibin_parser.rb -
```

## Running tests

Included are Unit tests for the LogiBin Parser. You can run these tests using RSpec:

```bash
rspec
```
