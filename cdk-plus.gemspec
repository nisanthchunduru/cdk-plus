# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = 'cdk-plus'
  spec.version = '0.1.0'
  spec.authors = ['Nisanth Chunduru']
  spec.summary = 'Swiss army knife for wrangling AWS CDK assemblies and CloudFormation stacks'
  spec.license = 'MIT'
  spec.homepage = 'https://github.com/nicholaschunduru/cdk-plus'

  spec.files = Dir['lib/**/*', 'bin/*']
  spec.bindir = 'bin'
  spec.executables = ['cdk-plus']
  spec.require_paths = ['lib']

  spec.required_ruby_version = '>= 3.0'

  spec.add_dependency 'aws-sdk-cloudformation', '~> 1'
  spec.add_dependency 'aws-sdk-route53', '~> 1'
  spec.add_dependency 'aws-sdk-s3', '~> 1'
  spec.add_dependency 'rexml', '~> 3'
  spec.add_dependency 'thor', '~> 1'

  spec.add_development_dependency 'ruby-lsp', '~> 0.23'
end
