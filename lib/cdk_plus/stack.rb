# frozen_string_literal: true

require 'aws-sdk-cloudformation'

module CdkPlus
  class Stack
    ACTIVE_STATUSES = %w[
      CREATE_COMPLETE
      CREATE_FAILED
      DELETE_FAILED
      IMPORT_COMPLETE
      ROLLBACK_COMPLETE
      UPDATE_COMPLETE
      UPDATE_ROLLBACK_COMPLETE
    ].freeze

    attr_reader :name

    def initialize(name, client: Aws::CloudFormation::Client.new)
      @name = name
      @client = client
    end

    class << self
      def matching(pattern, client: Aws::CloudFormation::Client.new)
        pattern = Regexp.new(pattern) unless pattern.is_a?(Regexp)
        stacks = []
        client.list_stacks(stack_status_filter: ACTIVE_STATUSES).each do |page|
          page.stack_summaries.each do |s|
            stacks << new(s.stack_name, client: client) if s.stack_name.match?(pattern)
          end
        end
        stacks.uniq(&:name)
      end
    end

    def resources
      res = []
      @client.list_stack_resources(stack_name: @name).each do |page|
        res.concat(page.stack_resource_summaries)
      end
      res
    end

    def exports
      results = []
      @client.list_exports.each do |page|
        page.exports.each do |exp|
          results << exp.name if exp.exporting_stack_id.split('/')[1] == @name
        end
      end
      results
    end

    def imports(export_name)
      names = []
      @client.list_imports(export_name: export_name).each do |page|
        page.imports.each { |s| names << (s.split('/')[1] || s) }
      end
      names
    rescue Aws::CloudFormation::Errors::ValidationError
      []
    end
  end
end
