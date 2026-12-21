# -*- mode: ruby -*-
# vi: set ft=ruby :

# This script to install common Kubernetes packages and is to be used
# in all VMS i.e both master and node VMs
$script = <<-SCRIPT
set -e

apt update
apt install nfs-common -y

mkdir -p /var/lib/rancher/k3s/server/manifests/
cp /vagrant/traefik-config.yaml /var/lib/rancher/k3s/server/manifests/traefik-config.yaml

curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION=v1.37.4+k3s1 sh -s -
curl -sfL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash -
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
echo "export KUBECONFIG=/etc/rancher/k3s/k3s.yaml" >> ~/.bashrc
kubectl config set-context --current --namespace=crczp

helm repo add jetstack https://charts.jetstack.io
helm repo add stakater https://stakater.github.io/stakater-charts
helm repo add cloudnative-pg https://cloudnative-pg.github.io/charts
helm repo add opensearch https://opensearch-project.github.io/helm-charts/
helm repo add valkey https://valkey.io/valkey-helm/
helm repo update

helm upgrade --install cnpg cloudnative-pg/cloudnative-pg \
  --namespace cnpg-system \
  --create-namespace \
  --version 0.30.0 \
  --set config.clusterWide=true \
  --wait

helm upgrade --install crczp-postgres /vagrant/helm/crczp-postgres \
  --namespace cnpg-system \
  --create-namespace \
  -f /vagrant/vagrant-values.yaml \
  --wait

helm upgrade --install opensearch opensearch/opensearch \
  --namespace opensearch \
  --create-namespace \
  --version 3.5.0 \
  -f /vagrant/values-opensearch.yaml \
  --wait

helm upgrade --install valkey valkey/valkey \
  --namespace valkey \
  --create-namespace \
  --version 1.1.1 \
  -f /vagrant/values-valkey.yaml \
  --wait

helm upgrade --install reloader stakater/reloader \
  --namespace reloader \
  --create-namespace \
  --version 2.2.21 \
  --wait

helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager \
  --create-namespace \
  --version v1.22.0 \
  --set crds.enabled=true \
  --wait

helm upgrade --install crczp-certs /vagrant/helm/crczp-certs \
  --namespace crczp \
  --create-namespace \
  -f /vagrant/vagrant-values.yaml \
  --wait

helm upgrade --install crczp-gen-users /vagrant/helm/crczp-gen-users \
  --namespace crczp \
  --create-namespace \
  -f /vagrant/vagrant-values.yaml \
  --wait

helm upgrade --install keycloak-operator oci://quay.io/keycloak/keycloak-operator-helm \
  --namespace keycloak-system \
  --create-namespace \
  --version 26.8.4 \
  --set operator.envs.QUARKUS_OPERATOR_SDK_CONTROLLERS_KEYCLOAKCONTROLLER_NAMESPACES=crczp \
  --set operator.envs.QUARKUS_OPERATOR_SDK_CONTROLLERS_KEYCLOAKREALMIMPORTCONTROLLER_NAMESPACES=crczp \
  --set operator.envs.QUARKUS_OPERATOR_SDK_CONTROLLERS_KEYCLOAKOIDCCLIENTCONTROLLER_NAMESPACES=crczp \
  --set operator.envs.QUARKUS_OPERATOR_SDK_CONTROLLERS_KEYCLOAKSAMLCLIENTCONTROLLER_NAMESPACES=crczp \
  --wait

helm upgrade --install keycloak-resource-operator oci://ghcr.io/hostzero-gmbh/charts/keycloak-operator \
  --namespace keycloak-resource-operator \
  --create-namespace \
  --version 0.16.0 \
  --wait

helm upgrade --install crczp-head /vagrant/helm/crczp-head \
  --namespace crczp \
  --create-namespace \
  -f /vagrant/vagrant-values.yaml \
  --timeout 15m \
  --atomic
SCRIPT

##
#  Vagrant confiuration
Vagrant.configure("2") do |config|
  config.vm.hostname = "k3s"
  config.vm.network "private_network", ip: "172.19.0.22"
  config.vm.provision "shell", inline: $script

  config.vm.provider "virtualbox" do |vb, override|
    override.vm.box = "bento/ubuntu-26.04"
    vb.memory = 10240
    vb.cpus = 4
  end

  config.vm.provider "libvirt" do |libvirt, override|
    override.vm.box = "bento/ubuntu-26.04"
    override.vm.synced_folder ".", "/vagrant", type: "nfs", nfs_udp: false, nfs_version: 4
    libvirt.memory = 10240
    libvirt.cpus = 4
    libvirt.driver = "kvm"
    libvirt.disk_bus = 'virtio'
    libvirt.nic_model_type = 'virtio'
  end
end
