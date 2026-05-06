# frozen_string_literal: true

require 'aws-sdk-cloudformation'
require_relative '../stack'
require_relative '../stack_dependency_tree'
require_relative '../s3_bucket'
require_relative '../route53_hosted_zone'

module CdkPlus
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

        puts "Found #{stacks.size} stack(s) matching"
        stacks.each { |s| puts "  - #{s.name}" }

        deletion_order = StackDependencyTree.new(stacks, client: @cf).deletion_order

        stacks_map = stacks.each_with_object({}) { |s, h| h[s.name] = s }
        deletion_order.each do |stack_names|
          threads = stack_names.map do |name|
            stack = stacks_map[name] || Stack.new(name, client: @cf)
            Thread.new { delete_stack(stack) }
          end
          threads.each(&:join)
        end
        puts "\nDone."
      end

      private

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
