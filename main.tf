terraform {
  required_providers {
    null = {
      source = "hashicorp/null"
    }
  }
}

provider "null" {}

locals {
  users_xml  = templatefile("templates/users.xml.tpl", {
    clickhouse_user = var.clickhouse_user
    clickhouse_pass = var.clickhouse_pass
    clickhouse_user_read = var.clickhouse_user_read
    clickhouse_pass_read = var.clickhouse_pass_read
  })

  config_xml = templatefile("templates/config.xml.tpl", {})
}

resource "null_resource" "clickhouse" {
  connection {
    type        = "ssh"
    user        = var.ssh_user
    host        = var.clickhouse_ip
    private_key = file(var.ssh_private_key)
  }

  provisioner "file" {
    content     = local.config_xml
    destination = "/tmp/config.xml"
  }

  provisioner "file" {
    content     = local.users_xml
    destination = "/tmp/users.xml"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo killall -9 apt apt-get dpkg debconf-communicate || true",
      "sudo rm -f /var/lib/dpkg/lock-frontend /var/lib/dpkg/lock",
      "sudo rm -f /var/lib/apt/lists/lock /var/cache/apt/archives/lock",
      "sudo rm -f /var/cache/debconf/config.dat /var/cache/debconf/passwords.dat /var/cache/debconf/templates.dat",
      "sudo dpkg --configure -a || true",
      "sudo apt-get clean",
      "sudo apt-get update -y",
      "sudo apt-get install -y apt-transport-https ca-certificates curl gnupg dirmngr",
      "sudo rm -f /usr/share/keyrings/clickhouse-keyring.gpg",
      "curl -fsSL 'https://packages.clickhouse.com/rpm/lts/repodata/repomd.xml.key' | sudo gpg --dearmor -o /usr/share/keyrings/clickhouse-keyring.gpg",
      "ARCH=$(dpkg --print-architecture)",
      "echo \"deb [signed-by=/usr/share/keyrings/clickhouse-keyring.gpg arch=$ARCH] https://packages.clickhouse.com/deb stable main\" | sudo tee /etc/apt/sources.list.d/clickhouse.list",
      "sudo apt-get update -y",
      "sudo DEBIAN_FRONTEND=noninteractive apt-get install -y clickhouse-server clickhouse-client",
      "sudo mv /tmp/config.xml /etc/clickhouse-server/config.xml",
      "sudo mv /tmp/users.xml /etc/clickhouse-server/users.xml",
      "sudo chown clickhouse:clickhouse /etc/clickhouse-server/config.xml /etc/clickhouse-server/users.xml",
      "sudo systemctl enable clickhouse-server",
      "sudo systemctl restart clickhouse-server"
    ]
  }
}
