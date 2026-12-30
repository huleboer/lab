# 6. AWS: a network, a bucket and a role

> **Estimate:** Read: ~20 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

Everything is on the emulator unless it says otherwise. `provider.tf` in `~/cloud/06-aws` sends all calls to `localhost:4566`; `-var target=real` sends them to Amazon.

### The network, the way AWS does it

```
VPC 10.20.0.0/16  (one region)
├── zone a:  public 10.20.0.0/24    private 10.20.10.0/24
├── zone b:  public 10.20.1.0/24    private 10.20.11.0/24
└── internet gateway
```

**A subnet is public because its route table points at an internet gateway.** Not because of its name, and not because of a setting on it. A machine there also needs a public address, and a security group that lets the traffic in. Those are the three things to check when "it doesn't answer".

A private subnet gets *out* through a NAT gateway, which costs by the hour and by the gigabyte, and is the classic surprise on a small bill. Traffic to S3 can go through a *gateway endpoint* instead, which is free.

| | Security group | Network ACL |
|---|---|---|
| Sits on | the network card | the subnet |
| Remembers connections | yes: the answer comes back by itself | **no**: open the way back too |
| Rules | only allow | allow and deny, in order |

### IAM in five lines

- A **policy** is JSON: *Effect, Action, Resource*, and perhaps *Condition*. Nothing is allowed until something allows it, and an explicit **Deny always wins**.
- A **role** is something you *become* for a while. It has two policies: who may become it (*trust*), and what it may do.
- Machines, functions and pipelines get roles. People log in through [IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/what-is.html). Access keys that last for ever are what gets leaked.
- The **root user** is for closing the account and little else: MFA on, no keys.
- `aws_iam_policy_document` writes the JSON for you, and finds spelling mistakes earlier.

### S3 in five lines

- The name is unique in the *world*, so use `bucket_prefix`.
- New buckets are closed to the public. Keep it that way, and put CloudFront in front if it is to be a web site.
- Versioning is the way back after "I deleted the wrong one". Add a lifecycle rule, or you pay for old versions for ever.
- Storage classes: cheaper to keep means dearer to fetch.
- Object Lock makes a backup that not even an administrator can delete.

## Exercises

Copy `provider.tf` from `~/cloud/06-aws`, or work there. The finished version: `~/cloud/solutions/06-aws`.

1. **The network.** One VPC with a public and a private subnet in each of two zones. Work out the addresses with `cidrsubnet`, and take the zones from a data source. The public ones get a route to an internet gateway.
2. **A security group** that lets HTTP in from everywhere and everything out, with a resource for each rule.
3. **A bucket** with versioning and an `index.html`. Fetch it with the CLI, change it, and get the old version back.
4. **A role** for EC2 that may read *that* bucket and nothing else. Read the finished JSON.
5. **A table** in DynamoDB. Put a line in from the CLI, and read it.
6. **Find the fault.** Take away `aws_route_table_association.public`. Which commands show that the subnet isn't public any more?
7. **For the exam:** a private machine must fetch files from S3, without a NAT gateway and without keys. Which two things do you need?
8. **Real AWS, if you want** (module 10 first): a plan with `-var target=real`. What would it cost for a month?

## How to solve

1. `cidrsubnet("10.20.0.0/16", 8, 10)` gives `10.20.10.0/24`: eight more bits, number ten. `slice(data.aws_availability_zones.all.names, 0, 2)` takes the first two zones. `tofu output subnets` should show four.
2. `aws_vpc_security_group_ingress_rule` and `…_egress_rule`. The older way, with `ingress` inside the group, still works, but **don't mix them**: they delete each other's rules. A group made by OpenTofu has *no* rule for traffic out, unlike one made in the console.
3. With the variables from module 1:

   ```bash
   b=$(tofu output -raw bucket)
   aws s3 cp s3://$b/index.html -                     # to the screen
   echo '<h1>Oops</h1>' | aws s3 cp - s3://$b/index.html
   aws s3api list-object-versions --bucket $b --query 'Versions[].[VersionId,IsLatest,LastModified]' --output table
   aws s3api get-object --bucket $b --key index.html --version-id OLD-ID old.html
   ```

   To make the old one current again, copy it on top of itself, or just run `tofu apply`: OpenTofu sees that the content isn't what the text says.
4. `aws iam get-role-policy --role-name web --policy-name read-pages`. `Resource` is `arn:aws:s3:::pages-…/*`, *the objects*. To list the bucket you need `s3:ListBucket` on the bucket itself, without `/*`. This difference is behind a good part of all "Access Denied".
5. ```bash
   aws dynamodb put-item --table-name visits --item '{"page":{"S":"/"},"n":{"N":"1"}}'
   aws dynamodb get-item --table-name visits --key '{"page":{"S":"/"}}'
   ```
6. `aws ec2 describe-route-tables --filters Name=association.subnet-id,Values=SUBNET` answers with an empty list: the subnet then uses the VPC's *main* table, which has no way out. In real AWS the *Reachability Analyzer* finds this for you.
7. A **gateway endpoint for S3** in the private subnets' route table, and an **instance profile** with the role.
8. The network, the bucket with one file, and the table on demand: nothing or cents. What costs is what isn't here: a NAT gateway, a load balancer, public IPv4 addresses (billed by the hour since 2024) and machines. [AWS Pricing Calculator](https://calculator.aws/).
