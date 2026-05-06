# cdk-plus

Swiss army knife for wrangling AWS CDK assemblies and CloudFormation stacks

## Installation

```bash
git clone https://github.com/nicholaschunduru/cdk-plus
cd cdk-plus
bundle install
```

## Usage

### Delete stacks

Delete CloudFormation stacks matching a name or pattern

```bash
cdk-plus delete-stacks "my-app-.*"
```

`delete-stacks` will delete stacks in an appropriate order and also empty any non-empty S3 buckets or Route53 hosted zones

#### Options

| Flag | Description |
|------|-------------|
| `--delete-dependents` | Also delete stacks that depend on the given deletable stacks |
