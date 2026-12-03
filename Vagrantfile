Vagrant.configure("2") do |config|

  ## Primera máquina
  config.vm.define "BBDDDAMARIS" do |db|
    db.vm.box = "ubuntu/focal64"
    db.vm.hostname = "servidorBBDDDAMARIS"

    db.vm.provider "virtualbox" do |vb|
      vb.name = "BBDDDAMARIS"
      vb.memory = 2048
      vb.cpus = 2
    end

    db.vm.network "forwarded_port", guest: 3306, host: 33060
    db.vm.network "private_network", ip: "192.168.56.31"

    db.vm.provision "shell", inline: <<-SHELL
      apt-get update
      apt-get install -y python3-pip
    SHELL
  end

  ## Segunda máquina
  config.vm.define "WEB0DAMARIS" do |web0|
    web0.vm.box = "ubuntu/focal64"
    web0.vm.hostname = "servidorWebDAMARIS"

    web0.vm.provider "virtualbox" do |vb|
      vb.name = "WEB0DAMARIS"
      vb.memory = 1024
      vb.cpus = 2
    end

    web0.vm.network "forwarded_port", guest: 80, host: 8080
    web0.vm.network "private_network", ip: "192.168.56.32"

    web0.vm.provision "shell", inline: <<-SHELL
      apt-get update
      apt-get install -y default-jre
    SHELL
  end

  ## Tercera máquina
  config.vm.define "WEB1DAMARIS" do |web1|
    web1.vm.box = "ubuntu/focal64"
    web1.vm.hostname = "servidorWeb2DAMARIS"

    web1.vm.provider "virtualbox" do |vb|
      vb.name = "WEB1DAMARIS"
      vb.memory = 2048
      vb.cpus = 2
    end

    web1.vm.network "forwarded_port", guest: 80, host: 9090
    web1.vm.network "private_network", ip: "192.168.56.33"

    web1.vm.provision "shell", inline: <<-SHELL
      apt-get update
      apt-get upgrade -y
    SHELL
  end

end
