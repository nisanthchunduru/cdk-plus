# frozen_string_literal: true

require 'aws-sdk-cloudformation'
require_relative '../stack'
require_relative '../stack_dependency_tree'
require_relative '../s3_bucket'
require_relative '../route53_hosted_zone'

module CdkPro
  module Commands
    class DeleteStacks
      def initialize(pattern, options = {})
        @pattern = Regexp.new(pattern)
        @options = options
        @cf = Aws::CloudFormation::Client.new
      end

      def run
        stacks = Stack.matching(@pattern, client: @cf)
        abort "No stacks matching /#{@pattern.source}/" if stacks.empty?

        if @options[:delete_dependents]
          stacks = include_dependents(stacks)
        end

        puts "Found #{stacks.size} stack(s) to delete:"
        stacks.each { |s| puts "  - #{s.name}" }

        ordered = StackDependencyTree.new(stacks.map(&:name), client: @cf).deletion_order
        puts "\nDeletion order:"
        ordered.each_with_index { |s, i| puts "  #{i + 1}. #{s}" }

        unless @options[:yes]
          print "\nProceed? [y/N] "
          abort 'Aborted.' unless $stdin.gets&.chomp&.downcase == 'y'
        end

        stack_map = stacks.each_with_object({}) { |s, h| h[s.name] = s }
        ordered.each { |name| delete_stack(stack_map[name]) }
        puts "\nDone."
      end

      private

      def include_dependents(stacks)
        known = stacks.each_with_object({}) { |s, h| h[s.name] = s }
        stacks.each do |stack|
          stack.exports.each do |export_name|
            stack.imports(export_name).each do |importer|
              next if known.key?(importer)
              dep = Stack.new(importer, client: @cf)
              known[importer] = dep
            end
          end
        end
        known.values
      end

      def delete_stack(stack)
        puts "\nDeleting stack: #{stack.name}"

        stack.resources.each do |r|
          id = r.physical_resource_id
          next if id.nil? || id.empty?

          case r.resource_type
          when 'AWS::S3::Bucket'
            puts "  Emptying S3 bucket: #{id}"
            S3Bucket.new(id).empty
          when 'AWS::Route53::HostedZone'
            puts "  Emptying hosted zone: #{id}"
            Route53HostedZone.new(id).empty
          end
        end

        @cf.delete_stack(stack_name: stack.name)
        puts "  Waiting for deletion..."
        @cf.wait_until(:stack_delete_complete, stack_name: stack.name) do |w|
          w.max_attempts = 120
          w.delay = 10
        end
        puts "  ✓ #{stack.name} deleted"
      rescue Aws::Waiters::Errors::WaiterFailed => e
        warn "  ✗ Failed to delete #{stack.name}: #{e.message}"
      end
    end
  end
end
