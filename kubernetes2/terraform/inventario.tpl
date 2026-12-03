[master]
%{ for nombre, ip in master ~}
${nombre} ansible_host=${ip}
%{ endfor ~}

[workers]
%{ for nombre, ip in workers ~}
${nombre} ansible_host=${ip}
%{ endfor ~}

[k8s:children]
master
workers

[all:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/id_rsa
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'
