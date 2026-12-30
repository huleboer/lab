package main

# One rule is written. Write the two others: no large machines, and no SSH from everywhere.

changed := [r | some r in input.resource_changes; r.change.actions[_] in {"create", "update"}]

deny contains msg if {
	some r in changed
	r.type in {"aws_s3_bucket", "aws_instance", "aws_security_group"}
	not r.change.after.tags.owner
	msg := sprintf("%s has no tag 'owner'", [r.address])
}
