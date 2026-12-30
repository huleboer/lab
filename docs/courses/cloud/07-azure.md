# 7. Azure: resource groups, roles and names

> **Estimate:** Read: ~20 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

### What is different from AWS

- **Everything lives in a resource group.** It has a region, but can hold things from others. Delete the group, and everything in it goes: the best clean-up there is, and the most dangerous command (`az group delete`).
- **Rights are given on a scope**: *who* + *role* + *where*. Where can be a management group, a subscription, a resource group or one resource, and it is **inherited downwards**. The three to know: *Reader*, *Contributor* (everything but giving rights) and *Owner*.
- **Entra ID isn't Azure RBAC.** Entra ID holds users, groups and programs, and has its own roles (*Global Administrator*). Owner of a subscription can't make users, and an administrator of users can't start a VM.
- **Two layers of rights for data.** *Contributor* on a storage account doesn't let you read the blobs with your own login. For that you need *Storage Blob Data Reader*.
- **A managed identity** is a login that Azure looks after for a machine or an app. *System-assigned* lives and dies with it; *user-assigned* is a resource of its own, which several can share.
- **Some names are unique in the world** (storage accounts: 3–24 small letters and digits, no hyphens), others in the group.
- A **network security group** has rules in order of priority; the lowest number wins. At the bottom are rules you can't delete: inside the virtual network everything is allowed, from the Internet nothing.

### Locks and policies

A **lock** (`CanNotDelete`, `ReadOnly`) stops even the owner until it is taken away. A **policy** says what may be made at all ("only in Norway East", "everything must have a tag"). Both are cheap, and on the AZ-104 exam.

### The emulator

`provider.tf` in `~/cloud/07-azure` uses the emulator's own metadata address (`environment = "stack"`), and a login that everybody knows. It answers over HTTPS with a certificate the lab has told the machine to trust. The emulator is younger than the AWS one, so expect gaps: the module sticks to what we have tried.

## Exercises

Work in `~/cloud/07-azure`. The finished version: `~/cloud/solutions/07-azure`.

The Azure emulator (0.20.0) forgets the *resource groups* when it restarts, but not what is in them. The plan then says that the group has been deleted; `tofu apply` puts it back. Real Azure doesn't do this.

1. **A group, a network and two subnets**, `web` and `data`, with `for_each`.
2. **A security group** that lets HTTP in from the Internet, on the subnet `web`.
3. **An identity** with the role *Reader* on the resource group, and nothing else.
4. **Compare with module 6.** Which resources did you need there that don't exist here, and the other way round?
5. **A lock.** Add an `azurerm_management_lock` with `CanNotDelete` on the group. What happens with `tofu destroy` in the real Azure?
6. **On paper:** a colleague is *Contributor* on the subscription, and gets "not authorized" when opening a blob in the portal with their own login. Why, and what do you do?
7. **On paper:** an NSG has *Deny all* at 200 and *Allow HTTPS* at 300. What happens, and how do you repair it?
8. **Real Azure, if you want** (module 10 first): `az login`, then a plan with `-var target=real -var subscription_id=…`. Make it, look at it in the portal, and delete the whole group.

## How to solve

1. `solutions/07-azure/main.tf`. Take name and region from the group (`azurerm_resource_group.main.name`), so that OpenTofu sees the order.
2. The security group and the connection to the subnet are two resources: `azurerm_network_security_group` and `azurerm_subnet_network_security_group_association`.
3. `azurerm_user_assigned_identity` and `azurerm_role_assignment` with `scope`, `role_definition_name` and `principal_id`. Note `principal_id`, not `client_id`: the first is *who it is* in the directory, the second is what a program logs in with.
4. No internet gateway and no route table: older virtual networks in Azure have a way out by themselves. In [new ones made with the API from after 31 March 2026](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access) the subnets are private, and you must add one, such as a NAT gateway. No zones on the subnets. In return: the resource group.
5. It fails with `ScopeLocked`. OpenTofu normally takes the lock away first, because the lock is in the same state. A lock that is to protect against *you* must be made somewhere else.
6. *Contributor* is about managing the account, not reading what is in it. Give *Storage Blob Data Reader* on the container, not on the whole subscription.
7. HTTPS is refused: 200 comes before 300, and the first rule that fits decides. Give the allow rule a lower number than 200.
8. `az group delete --name rg-course` takes all of it, but then the state doesn't know. Use `tofu destroy`, and check afterwards with `az group list -o table`.
