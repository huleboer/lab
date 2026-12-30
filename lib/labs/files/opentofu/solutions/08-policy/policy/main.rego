package main

changed := [r | some r in input.resource_changes; r.change.actions[_] in {"create", "update"}]

deny contains msg if {
	some r in changed
	r.type in {"aws_s3_bucket", "aws_instance", "aws_security_group"}
	not r.change.after.tags.owner
	msg := sprintf("%s has no tag 'owner'", [r.address])
}

allowed := {"t3.micro", "t3.small"}

deny contains msg if {
	some r in changed
	r.type == "aws_instance"
	not r.change.after.instance_type in allowed
	msg := sprintf("%s is a %s; allowed: %s", [r.address, r.change.after.instance_type, concat(", ", allowed)])
}

deny contains msg if {
	some r in changed
	r.type == "aws_security_group"
	some rule in r.change.after.ingress
	rule.from_port <= 22
	rule.to_port >= 22
	"0.0.0.0/0" in rule.cidr_blocks
	msg := sprintf("%s lets the whole world in on SSH", [r.address])
}

# A warning doesn't stop the pipeline
warn contains msg if {
	some r in input.resource_changes
	"delete" in r.change.actions
	msg := sprintf("%s will be deleted", [r.address])
}
