# Unit tests for tf-atom-lambda-permission-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Assertions target plan-KNOWN values only (the tf-label id string,
# resource count, and input pass-throughs). Computed attributes such as
# the permission's real id/arn are unknown under a mock provider, so we
# never assert on those.
#
# Run:         terraform test -test-directory=tests/unit
# Run verbose: terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  # tf-label context
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module-specific required inputs
  function_name = "eg-test-thing-fn"
  principal     = "events.amazonaws.com"
  source_arn    = "arn:aws:events:us-east-1:123456789012:rule/eg-test-thing-rule"
}

# ---------------------------------------------------------------------------
# When enabled (default), the module creates the permission and the
# statement_id equals the tf-label id ("eg-test-thing").
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "enabled output should be true when the module is enabled"
  }

  assert {
    condition     = output.statement_id == "eg-test-thing"
    error_message = "statement_id should equal the tf-label id 'eg-test-thing'"
  }

  assert {
    condition     = length(aws_lambda_permission.this) == 1
    error_message = "exactly one aws_lambda_permission resource should be planned when enabled"
  }
}

# ---------------------------------------------------------------------------
# When disabled, no resources are created and outputs collapse to null/false.
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "enabled output should be false when the module is disabled"
  }

  assert {
    condition     = length(aws_lambda_permission.this) == 0
    error_message = "no aws_lambda_permission resource should be planned when disabled"
  }

  assert {
    condition     = output.statement_id == null
    error_message = "statement_id should be null when the module is disabled"
  }
}
