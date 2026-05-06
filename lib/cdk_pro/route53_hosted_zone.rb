# frozen_string_literal: true

require 'aws-sdk-route53'

module CdkPro
  class Route53HostedZone
    attr_reader :zone_id

    def initialize(zone_id, client: Aws::Route53::Client.new)
      @zone_id = zone_id
      @client = client
    end

    def empty
      @client.list_resource_record_sets(hosted_zone_id: @zone_id).each do |page|
        changes = page.resource_record_sets
          .reject { |rr| %w[NS SOA].include?(rr.type) }
          .map { |rr| { action: 'DELETE', resource_record_set: rr } }
        next if changes.empty?
        @client.change_resource_record_sets(
          hosted_zone_id: @zone_id,
          change_batch: { changes: changes }
        )
      end
    rescue Aws::Route53::Errors::NoSuchHostedZone
      puts "    Hosted zone #{@zone_id} already gone"
    end
  end
end
