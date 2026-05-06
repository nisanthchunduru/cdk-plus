# frozen_string_literal: true

require 'thor'
require_relative 'commands/delete_stacks'

module CdkPro
  class CLI < Thor
    desc 'delete_stacks PATTERN', 'Delete CloudFormation stacks matching a name or pattern'
    option :yes, type: :boolean, aliases: '-y', desc: 'Skip confirmation'
    option :delete_dependents, type: :boolean, default: false, desc: 'Also delete stacks that import from matched stacks'
    def delete_stacks(pattern)
      Commands::DeleteStacks.new(pattern, options).run
    end
  end
end
