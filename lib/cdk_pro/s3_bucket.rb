# frozen_string_literal: true

require 'aws-sdk-s3'

module CdkPro
  class S3Bucket
    attr_reader :name

    def initialize(name, client: Aws::S3::Client.new)
      @name = name
      @client = client
    end

    def empty
      @client.list_object_versions(bucket: @name).each do |page|
        objects = (page.versions + page.delete_markers).map do |v|
          { key: v.key, version_id: v.version_id }
        end
        next if objects.empty?
        @client.delete_objects(bucket: @name, delete: { objects: objects, quiet: true })
      end
    rescue Aws::S3::Errors::NoSuchBucket
      puts "    Bucket #{@name} doesn't exist"
    end
  end
end
