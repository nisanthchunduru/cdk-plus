# frozen_string_literal: true

require 'tsort'

module CdkPlus
  class DependencyTree
    include TSort

    def initialize
      @edges = Hash.new { |h, k| h[k] = [] }
      @nodes = []
    end

    def add_node(node) = @nodes << node
    def add_edge(from, to) = @edges[from] << to
    def sorted = tsort

    def ranks
      tsort_each_strongly_connected_component.slice_when do |a, b|
        @edges[b.first].any? { |dep| a.include?(dep) }
      end.map(&:flatten).to_a
    end

    private

    def tsort_each_node(&block) = @nodes.each(&block)
    def tsort_each_child(node, &block) = @edges[node].each(&block)
  end
end
