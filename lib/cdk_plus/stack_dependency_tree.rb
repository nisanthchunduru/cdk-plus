# frozen_string_literal: true

require 'set'
require_relative 'stack'
require_relative 'dependency_tree'

module CdkPlus
  class StackDependencyTree
    def initialize(stacks, client: Aws::CloudFormation::Client.new)
      @stacks = stacks.map { |s| s.is_a?(Stack) ? s : Stack.new(s, client: client) }
      @stack_set = @stacks.map(&:name).to_set
    end

    def deletion_order
      tree = DependencyTree.new
      @stacks.each { |s| tree.add_node(s.name) }
      @stacks.each do |stack|
        stack.exports.each do |export_name|
          stack.imports(export_name).each do |importer|
            tree.add_edge(stack.name, importer) if @stack_set.include?(importer)
          end
        end
      end
      tree.sorted
    end
  end
end
