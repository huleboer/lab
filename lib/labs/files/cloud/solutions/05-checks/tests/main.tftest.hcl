# tofu test: no cloud and no login, because the provider is a mock
mock_provider "aws" {}

run "dev_is_small" {
  command = plan
  assert {
    condition     = aws_instance.web.instance_type == "t3.micro"
    error_message = "dev should be a t3.micro"
  }
}

run "prod_is_larger" {
  command = plan
  variables {
    environment = "prod"
  }
  assert {
    condition     = aws_instance.web.instance_type == "t3.small"
    error_message = "prod should be a t3.small"
  }
}

run "refuses_the_whole_internet" {
  command = plan
  variables {
    admin_cidr = "0.0.0.0/0"
  }
  expect_failures = [var.admin_cidr]
}
