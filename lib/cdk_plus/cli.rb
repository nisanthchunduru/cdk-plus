# frozen_string_literal: true

require 'thor'
require_relative 'commands/delete_stacks'

module CdkPlus
  class CLI < Thor
    map 'delete-stacks' => :delete_stacks

    desc 'delete-stacks PATTERN', 'Delete CloudFormation stacks matching a name or pattern'
    option :delete_dependents, type: :boolean, default: false, desc: 'Also delete stacks that import from matched stacks'
    def delete_stacks(pattern)
      Commands::DeleteStacks.new(pattern, options).run
    end
  end
end
