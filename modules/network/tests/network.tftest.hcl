mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = { names = ["us-east-1a", "us-east-1b", "us-east-1c"] }
  }
}

variables {
  name = "platform"
}

run "one_nat_gateway_per_zone_by_default" {
  command = plan

  assert {
    condition     = length(module.vpc.natgw_ids) == 2
    error_message = "Expected one NAT gateway in each of the two zones."
  }
}

run "single_nat_gateway" {
  command = plan

  variables {
    single_nat_gateway = true
  }

  assert {
    condition     = length(module.vpc.natgw_ids) == 1
    error_message = "Expected exactly one NAT gateway."
  }
}

run "small_range_is_refused" {
  command = plan

  variables {
    cidr = "10.0.0.0/22"
  }

  expect_failures = [var.cidr]
}
