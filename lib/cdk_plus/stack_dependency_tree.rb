# frozen_string_literal: true

require 'set'
require_relative 'stack'
require_relative 'dependency_tree'

module CdkPlus
  class StackDependencyTree
    def initialize(stacks, client: Aws::CloudFormation::Client.new)
      @client = client
      @stacks = stacks.map { |s| s.is_a?(Stack) ? s : Stack.new(s, client: client) }
    end

    # Returns an array of arrays — each inner array contains stack names
    # that can be deleted in parallel. Automatically includes dependents.
    def deletion_order
      all_stacks = resolve_dependents
      stack_set = all_stacks.map(&:name).to_set

      tree = DependencyTree.new
      all_stacks.each { |s| tree.add_node(s.name) }
      all_stacks.each do |stack|
        stack.exports.each do |export_name|
          stack.imports(export_name).each do |importer|
            tree.add_edge(stack.name, importer) if stack_set.include?(importer)
          end
        end
      end
      tree.ranks
    end

    private

    def resolve_dependents
      known = @stacks.each_with_object({}) { |s, h| h[s.name] = s }
      @stacks.each do |stack|
        stack.exports.each do |export_name|
          stack.imports(export_name).each do |importer|
            next if known.key?(importer)
            known[importer] = Stack.new(importer, client: @client)
          end
        end
      end
      known.values
    end
  end
end
