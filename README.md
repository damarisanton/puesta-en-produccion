# Infraestructura como código y contenedores: de Vagrant a un cluster Kubernetes automatizado

Conjunto de proyectos prácticos realizados durante el curso de *Introducción a la
puesta en producción segura*. Recorre el ciclo completo de un despliegue: máquinas
virtuales, configuración, contenedores, orquestación y, como cierre, un cluster
Kubernetes creado de forma totalmente automatizada con Terraform y Ansible.

## Contenido

| Carpeta | Descripción |
|---|---|
| `Vagrantfile` | Tres máquinas Ubuntu 20.04 en VirtualBox con red privada, redirección de puertos y paquetes aprovisionados al crearlas |
| `terraform/` | Tres máquinas virtuales en Proxmox (clonadas desde plantilla con cloud-init) con hostname y paquetes configurados por `remote-exec` |
| `ansible/` | Playbook para configurar los servidores web: usuario, sustitución de Apache por nginx, comprobación del servicio y publicación de una página |
| `docker1/` | Balanceador de carga nginx delante de un servidor Apache y un servidor nginx, sin volúmenes |
| `docker2/` | Aplicación PHP con PostgreSQL, Adminer, Apache como proxy, Fluentd, Elasticsearch y Kibana con Docker Compose |
| `kubernetes/` | La aplicación anterior en Kubernetes con PV/PVC, Secrets, ConfigMaps y un registro propio de imágenes. Incluye configuración para `kind` |
| `kubernetes2/` | Cluster Kubernetes de tres nodos creado con Terraform y Ansible, con una aplicación web desplegada |

## Proyecto principal: cluster Kubernetes automatizado (`kubernetes2/`)

```
Terraform ──► Proxmox ──► 3 VMs Ubuntu (1 control plane + 2 workers)
                 │
Ansible ─────────┴──► containerd + kubeadm en los tres nodos
                      kubeadm init (master) / kubeadm join (workers)
                      red de pods (Flannel)
                      Deployment nginx (2 réplicas) + Service NodePort
```

Terraform genera el inventario de Ansible a partir de las máquinas creadas, de forma
que ambas herramientas comparten una única fuente de verdad. El playbook es
idempotente: se puede ejecutar varias veces sin efectos secundarios.

### Uso

```bash
cd kubernetes2/terraform
cp terraform.tfvars.example terraform.tfvars   # añadir el token de la API de Proxmox
terraform init && terraform apply

cd ../ansible
ansible-playbook site.yml
```

Requisitos: Proxmox con una plantilla Ubuntu con cloud-init, Terraform, Ansible y una
clave SSH en `~/.ssh/id_rsa`.

## Aplicación con logs centralizados (`docker2/` y `kubernetes/`)

Una tienda de videojuegos en PHP sobre PostgreSQL. Apache actúa de proxy hacia PHP-FPM
y registra los accesos, que Fluentd recoge y envía a Elasticsearch para consultarlos en
Kibana. La misma arquitectura se despliega con Docker Compose y con manifiestos de
Kubernetes, donde Fluentd se ejecuta como sidecar compartiendo un volumen de logs con
Apache.

## Aspectos de seguridad

- El token de la API de Proxmox se pasa como variable sensible y no se versiona.
- Acceso a las máquinas mediante clave SSH.
- Credenciales de la base de datos en Secrets de Kubernetes y no en los manifiestos.
- PHP y PostgreSQL no se exponen fuera del cluster; solo se publican los servicios
  necesarios para la demostración.
- Los logs de acceso se centralizan para poder trazar peticiones.
- Versiones de los paquetes de Kubernetes fijadas (`apt hold`).

## Incidencias resueltas

- **Bloqueo de apt en máquinas recién creadas**: `cloud-init` y `unattended-upgrades`
  mantenían el bloqueo de dpkg. El playbook espera a `cloud-init` y detiene el servicio.
- **Condición `disk-pressure` en los nodos**: la plantilla tenía 4 GB y el kubelet
  marcaba los nodos como no planificables. Se amplió el disco desde Terraform.
- **Incompatibilidad Fluentd con Elasticsearch 8**: el cliente era más reciente que el
  servidor; se fijó la gema `elasticsearch` en la versión 8.13.0.
- **Ausencia de `config.toml` en containerd 2.x**: se genera desde el playbook con
  `SystemdCgroup` activado.
- **Paquete `conntrack` ausente** en la comprobación previa de `kubeadm`.
- **Conectividad con Proxmox**: solapamiento de la red NAT de VMware con la red de las
  máquinas del laboratorio.

## Limitaciones

Es un entorno de laboratorio, no una configuración de producción:

- La conexión con Proxmox usa `insecure = true` (certificado autofirmado).
- Las actualizaciones automáticas se detienen durante el aprovisionamiento; debería
  restablecerse una política de parches después.
- El cluster usa la configuración por defecto de kubeadm: faltan `NetworkPolicy`,
  endurecimiento de RBAC, Pod Security Standards y cifrado de Secrets en reposo.
- Los Secrets de Kubernetes están codificados en base64, no cifrados.
- Las imágenes de contenedor no se escanean en busca de vulnerabilidades.

## Tecnologías

Vagrant · Terraform · Ansible · Proxmox · Docker · Docker Compose · Kubernetes · kind ·
nginx · Apache · PostgreSQL · PHP · Fluentd · Elasticsearch · Kibana

## Autora

Damaris Antón
