# Kubernetes Cluster Setup with Vagrant and Ansible

Automated Kubernetes cluster deployment using **Vagrant** for virtual machine provisioning and **Ansible** for configuration management.

This project provisions a multi-node Kubernetes cluster using Ubuntu 22.04, containerd, kubeadm, and Cilium.

---

## Overview

This project provides an automated solution for deploying and managing a Kubernetes cluster consisting of:

- **Control Plane:** 1 master node
- **Worker Nodes:** 2 worker nodes
- **Operating System:** Ubuntu 22.04 (Jammy)
- **Container Runtime:** containerd
- **CNI Plugin:** Cilium
- **Kubernetes Version:** v1.35
- **Infrastructure Provider:** VirtualBox
- **Automation:** Vagrant and Ansible

The infrastructure is designed to be reusable. You can stop and restart your virtual machines without losing installed packages, Kubernetes configurations, or cluster state.

---

## Prerequisites

Ensure the following tools are installed on your Linux host:

- [Vagrant](https://www.vagrantup.com/) (2.3.0+)
- [VirtualBox](https://www.virtualbox.org/) (6.1+)
- [Ansible](https://www.ansible.com/) (2.15+)
- Git

**Recommended host resources:**

- At least 16 GB RAM
- Multi-core CPU with hardware virtualization enabled
- Sufficient disk space for three Ubuntu virtual machines

---

## Architecture

The Kubernetes cluster consists of one control-plane node and two worker nodes.

| Node | Vagrant Machine Name | Hostname | IP Address | RAM | CPU |
|---|---|---|---|---|---|
| Control Plane | `control-plane` | `k8s-master` | `192.168.56.10` | 4 GB | 2 |
| Worker 01 | `worker-node-01` | `k8s-node-01` | `192.168.56.11` | 3 GB | 2 |
| Worker 02 | `worker-node-02` | `k8s-node-02` | `192.168.56.12` | 3 GB | 2 |
| **Total** | **3 VMs** | | | **10 GB** | **6** |

### Infrastructure Details

| Component | Configuration |
|---|---|
| Hypervisor | VirtualBox |
| Provisioning | Vagrant |
| Configuration Management | Ansible |
| Operating System | Ubuntu 22.04 LTS |
| Container Runtime | containerd |
| Kubernetes Installation | kubeadm |
| CNI | Cilium |
| Control Plane IP | 192.168.56.10 |
| Worker 01 IP | 192.168.56.11 |
| Worker 02 IP | 192.168.56.12 |

---

## Network Architecture

Each virtual machine has two Ethernet network interfaces.

**1. NAT Interface (enp0s3)**

The NAT interface provides internet access to the virtual machines.

It is used for:
- Downloading Ubuntu packages.
- Downloading containerd and Kubernetes packages.
- Pulling container images.
- Accessing external repositories.

**2. Host-Only Interface (enp0s8)**

The Host-Only interface provides private network communication between the Linux host and all three virtual machines.

It is used for:
- Kubernetes control-plane communication.
- Worker node communication.
- kubeadm node joining.
- Private SSH access.
- Inter-node networking.

### Ethernet Network Diagram

```text
                     INTERNET
                         |
                         |
                  Physical Wi-Fi
                    (wlp3s0)
                         |
                  +--------------+
                  |  Linux Host  |
                  |              |
                  | 192.168.1.6  |
                  +--------------+
                         |
              +----------+----------+
              |                     |
        NAT VirtualBox        Host-Only Adapter
          Networking              vboxnet0
              |                     |
              |                 192.168.56.1
              |                     |
      +-------+-------+-------------+-------------+
      |               |             |             |
      |               |             |             |
  +----------------+  |   +----------------+  +----------------+
  | Control Plane  |  |   | Worker Node 01 |  | Worker Node 02 |
  |                |  |   |                |  |                |
  | enp0s3         |  |   | enp0s3         |  | enp0s3         |
  | NAT            |  |   | NAT            |  | NAT            |
  | 10.0.2.15      |  |   | 10.0.2.x       |  | 10.0.2.x       |
  |                |  |   |                |  |                |
  | enp0s8         |  |   | enp0s8         |  | enp0s8         |
  | 192.168.56.10  |  |   | 192.168.56.11 |  | 192.168.56.12 |
  |                |  |   |                |  |                |
  +----------------+  |   +----------------+  +----------------+
          |           |          |                  |
          +-----------+----------+------------------+
                     |
              HOST-ONLY NETWORK
                192.168.56.0/24
                     |
          Kubernetes Node Communication
```

**Network Interface Summary**

| Node | Interface | Network Type | IP Address | Purpose |
|---|---|---|---|---|
| Host | wlp3s0 | Wi-Fi | 192.168.1.6 | Internet |
| Host | vboxnet0 | Host-Only | 192.168.56.1 | Host-to-VM communication |
| Control Plane | enp0s3 | NAT | 10.0.2.15 | Internet access |
| Control Plane | enp0s8 | Host-Only | 192.168.56.10 | Kubernetes communication |
| Worker 01 | enp0s8 | Host-Only | 192.168.56.11 | Kubernetes communication |
| Worker 02 | enp0s8 | Host-Only | 192.168.56.12 | Kubernetes communication |

> Note: NAT addresses are assigned by VirtualBox and may differ between virtual machines. The Host-Only addresses are statically configured in the Vagrantfile.

### Kubernetes Network Configuration

| Network | CIDR |
|---|---|
| Host-Only Network | `192.168.56.0/24` |
| Pod Network | `10.244.0.0/16` |
| Service Network | `10.96.0.0/12` |

The Pod Network CIDR must match the Cilium IPAM configuration used during cluster installation.

---

## Project Structure

```text
.
├── ansible/
│   ├── ansible.cfg
│   ├── inventory/
│   │   └── hosts.ini
│   └── playbooks/
│       ├── 01_swapoff.yml
│       ├── 02_kernel_module.yml
│       ├── 03_sysctl_config.yml
│       ├── 04_containerd.yml
│       ├── 05_kubernetes_tools.yml
│       ├── 06_kubeadm_init.yml
│       ├── 07_control_plane_init.yml
│       ├── 08_cilium.yml
│       └── 09_worker_join.yml
├── vagrant/
│   └── Vagrantfile
├── vagrant-up.sh
├── vagrant-down.sh
├── ansible-notes.md
├── ansible-vagrant-setup.md
├── ssh-vagrant-setup.md
└── README.md
```

---

## Quick Start

### 1. Clone the Repository

```bash
git clone <repository-url>
cd <repository-name>
```

### 2. Start the Virtual Machines

```bash
./vagrant-up.sh
```

Alternatively:

```bash
cd vagrant
vagrant up
```

This starts the following virtual machines:

| Machine Name | Hostname | IP Address |
|---|---|---|
| control-plane | k8s-master | 192.168.56.10 |
| worker-node-01 | k8s-node-01 | 192.168.56.11 |
| worker-node-02 | k8s-node-02 | 192.168.56.12 |

Check their status:

```bash
vagrant status
```

### 3. Verify VM Networking

Connect to the control plane:

```bash
vagrant ssh control-plane
```

Check network interfaces:

```bash
ip -br addr
```

Expected Host-Only interface:

```text
enp0s8    UP    192.168.56.10/24
```

Test connectivity to the worker nodes:

```bash
ping -c 4 192.168.56.11
ping -c 4 192.168.56.12
```

Repeat the network verification for both worker nodes.

### 4. Configure the Kubernetes Cluster Using Ansible

Navigate to the Ansible directory:

```bash
cd ansible
```

Run the playbooks in the following order.

**System Preparation (All Nodes)**

```bash
ansible-playbook playbooks/01_swapoff.yml
ansible-playbook playbooks/02_kernel_module.yml
ansible-playbook playbooks/03_sysctl_config.yml
```

**Container Runtime Installation (All Nodes)**

```bash
ansible-playbook playbooks/04_containerd.yml
```

**Kubernetes Tools Installation (All Nodes)**

```bash
ansible-playbook playbooks/05_kubernetes_tools.yml
ansible-playbook playbooks/06_kubeadm_init.yml
```

**Control Plane Initialization**

```bash
ansible-playbook playbooks/07_control_plane_init.yml
```

**Cilium CNI Installation**

```bash
ansible-playbook playbooks/08_cilium.yml
```

**Worker Node Joining**

```bash
ansible-playbook playbooks/09_worker_join.yml
```

> Important: Execute each playbook sequentially. Verify that each playbook completes successfully before proceeding to the next one.

---

## Accessing the Kubernetes Cluster

### SSH into the Control Plane

From the `vagrant/` directory:

```bash
vagrant ssh control-plane
```

Note: `control-plane` is the Vagrant machine name. `k8s-master` is the hostname inside Ubuntu.

### Check Cluster Status

```bash
sudo kubectl get nodes \
  --kubeconfig=/etc/kubernetes/admin.conf
```

Check all Kubernetes pods:

```bash
sudo kubectl get pods -A \
  --kubeconfig=/etc/kubernetes/admin.conf
```

---

## Managing Virtual Machines

The Vagrant VMs are persistent. Stopping or restarting them does not delete their virtual disks or installed software.

### Start the Cluster

```bash
./vagrant-up.sh
```

Or:

```bash
cd vagrant
vagrant up
```

Starts existing VMs. If they are already running, Vagrant leaves them running.

### Stop the Cluster Safely

```bash
./vagrant-down.sh
```

Or:

```bash
cd vagrant
vagrant halt
```

This performs a graceful shutdown of all VMs.

**What is preserved?**

- Ubuntu operating system
- Installed packages
- containerd configuration
- Kubernetes components
- Kubernetes cluster configuration
- Cilium installation
- Persistent data stored on the VM disks

### Suspend the Cluster

```bash
cd vagrant
vagrant suspend
```

Suspends the VMs and saves their current state.

Resume them using:

```bash
vagrant resume
```

### Restart the VMs

```bash
cd vagrant
vagrant reload
```

Restarts the VMs without deleting their disks.

### Run Provisioning Again

```bash
cd vagrant
vagrant provision
```

Runs the configured Vagrant provisioners again.

For a specific VM:

```bash
vagrant provision control-plane
```

> Warning: Provisioning can modify the VM depending on the provisioner configuration. Ansible playbooks may reinstall packages or change existing configurations. Review the tasks before rerunning them.

### Check VM Status

```bash
cd vagrant
vagrant status
```

### Important: Commands to Avoid

Do not use the following command during normal cluster shutdown:

```bash
vagrant destroy -f
```

This deletes the Vagrant virtual machines and their associated virtual disks, including installed Kubernetes components and cluster state.

Use `vagrant halt` instead when you want to preserve your cluster.

---

## Playbook Details

### System Preparation (All Nodes)

| Playbook | Description |
|---|---|
| `01_swapoff.yml` | Disables swap memory |
| `02_kernel_module.yml` | Loads required kernel modules, including overlay and br_netfilter |
| `03_sysctl_config.yml` | Configures IP forwarding and bridge network filtering |

### Container Runtime (All Nodes)

| Playbook | Description |
|---|---|
| `04_containerd.yml` | Installs containerd and configures the systemd cgroup driver |

### Kubernetes Tools (All Nodes)

| Playbook | Description |
|---|---|
| `05_kubernetes_tools.yml` | Installs kubeadm, kubelet, and kubectl with version pinning |
| `06_kubeadm_init.yml` | Configures kubelet to use the Host-Only network interface |

### Control Plane Setup

| Playbook | Description |
|---|---|
| `07_control_plane_init.yml` | Initializes the Kubernetes control plane using kubeadm |
| `08_cilium.yml` | Installs Cilium CNI with cluster-pool IPAM |

### Worker Node Setup

| Playbook | Description |
|---|---|
| `09_worker_join.yml` | Joins both worker nodes to the Kubernetes cluster |

---

## Verification

### Check Kubernetes Nodes

```bash
sudo kubectl get nodes \
  --kubeconfig=/etc/kubernetes/admin.conf
```

All three nodes should eventually report `Ready`.

### Check Kubernetes Pods

```bash
sudo kubectl get pods -A \
  --kubeconfig=/etc/kubernetes/admin.conf
```

### Check Cilium Status

```bash
sudo cilium status
```

### Run Cilium Connectivity Tests

```bash
sudo cilium connectivity test
```

---

## Troubleshooting

### 1. Nodes Not Ready

Check Cilium status:

```bash
sudo cilium status
```

Check kubelet logs:

```bash
sudo journalctl -u kubelet -f
```

Check node status:

```bash
sudo kubectl get nodes -o wide \
  --kubeconfig=/etc/kubernetes/admin.conf
```

### 2. Network Issues

Check the Host-Only interface:

```bash
ip addr show enp0s8
```

Check connectivity:

```bash
ping -c 4 192.168.56.10
ping -c 4 192.168.56.11
ping -c 4 192.168.56.12
```

Check required kernel modules:

```bash
lsmod | grep -E 'overlay|br_netfilter'
```

### 3. Worker Node Join Failure

Generate a new join command on the control plane:

```bash
sudo kubeadm token create --print-join-command
```

Check containerd:

```bash
sudo systemctl status containerd
```

Check kubelet:

```bash
sudo systemctl status kubelet
```

### 4. Container Runtime Issues

Check containerd:

```bash
sudo systemctl status containerd
```

Check containerd logs:

```bash
sudo journalctl -u containerd -f
```

---

## Cleanup

### Recommended: Stop VMs Without Deleting Anything

```bash
./vagrant-down.sh
```

This shuts down all virtual machines while preserving their virtual disks and installed configurations.

### Permanent Removal (Destructive)

Only when you intentionally want to delete the entire lab:

```bash
cd vagrant
vagrant destroy -f
```

**Warning:** This removes the Vagrant VMs and their virtual disks. Kubernetes installations and cluster state stored inside those VMs will be lost.

---

## Documentation

Additional project documentation:

- [Ansible and Vagrant Setup](ansible-vagrant-setup.md) – Detailed infrastructure and automation setup.
- [SSH Vagrant Setup](ssh-vagrant-setup.md) – SSH configuration and access.
- [Ansible Notes](ansible-notes.md) – Ansible usage and operational notes.

---

## Important Notes

- Use `vagrant halt` for normal cluster shutdown.
- Use `vagrant up` to restart existing VMs.
- Use `vagrant provision` only when you intentionally want to rerun provisioning.
- Keep the `.vagrant` directory and VirtualBox VM disks intact.
- Use the Host-Only IP addresses for Kubernetes node communication.
- Ensure the Pod CIDR configured in kubeadm and Cilium is consistent.
- Run Ansible playbooks in the documented order.

**The goal of this project is to maintain a reusable Kubernetes lab environment that can be stopped, restarted, and reconfigured without repeatedly rebuilding the entire cluster.**
