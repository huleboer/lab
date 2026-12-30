# Ubuntu's small cloud image: the template that comes with CloudStack is a CentOS from 2010.
# (CloudStack doesn't follow redirects, so the address must be the file itself.)
resource "cloudstack_template" "ubuntu" {
  name             = "Ubuntu 26.04 minimal"
  url              = "https://cloud-images.ubuntu.com/minimal/releases/resolute/release/ubuntu-26.04-minimal-cloudimg-amd64.img"
  format           = "QCOW2"
  hypervisor       = "KVM"
  os_type          = "Ubuntu 24.04 LTS"
  zone             = "zone1"
  is_ready_timeout = 1800
}

variable "ssh_public_key" {
  type = string
}

resource "cloudstack_network" "app" {
  name             = "app"
  cidr             = "10.1.1.0/24"
  network_offering = "DefaultIsolatedNetworkOfferingWithSourceNatService"
  zone             = "zone1"
}

resource "cloudstack_egress_firewall" "app" {
  network_id = cloudstack_network.app.id
  rule {
    cidr_list = ["10.1.1.0/24"]
    protocol  = "all"
  }
}

resource "cloudstack_ssh_keypair" "me" {
  name       = "me"
  public_key = var.ssh_public_key
}

resource "cloudstack_instance" "web" {
  name             = "web1"
  service_offering = "Small Instance"
  template         = cloudstack_template.ubuntu.id
  zone             = "zone1"
  network_id       = cloudstack_network.app.id
  keypair          = cloudstack_ssh_keypair.me.name
  expunge          = true
  user_data        = <<-X
    #cloud-config
    packages: [nginx-light]
  X
}

resource "cloudstack_ipaddress" "web" {
  network_id = cloudstack_network.app.id
  zone       = "zone1"
}

resource "cloudstack_firewall" "web" {
  ip_address_id = cloudstack_ipaddress.web.id
  rule {
    cidr_list = ["0.0.0.0/0"]
    protocol  = "tcp"
    ports     = ["22", "80"]
  }
}

resource "cloudstack_port_forward" "web" {
  ip_address_id = cloudstack_ipaddress.web.id
  dynamic "forward" {
    for_each = [22, 80]
    content {
      protocol           = "tcp"
      private_port       = forward.value
      public_port        = forward.value
      virtual_machine_id = cloudstack_instance.web.id
    }
  }
}

output "address" {
  value = cloudstack_ipaddress.web.ip_address
}
