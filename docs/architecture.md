# Architecture and security model

## Persistent state is per node

The runtime root filesystem is disposable. Persist only node identity and
configuration that must survive a reboot: Kubernetes identity, SSH host keys,
and the FreeIPA client bundle. User homes remain on their existing Kerberos NFS
server and are mounted through autofs.

The state server must export each node's directory only to that node. Do not
put host keytabs in a subnet-wide writable NFS export: any client able to mount
another node's directory can impersonate that node to Kerberos services.

## FreeIPA bundle

Create the bundle only after a successful client enrollment. It contains the
client-generated configuration, CA certificate, SSSD configuration, Kerberos
configuration, and host keytab. Store it in a secret-management system, then
seed it into the corresponding node state directory with mode `0600`.

At boot, `netboot-freeipa-restore.service` restores the bundle before SSSD,
`rpc-gssd`, and autofs start. The service deliberately fails if the bundle is
missing; a node should not silently schedule workloads with a local substitute
for a shared home directory.

## Workload path compatibility

Many workload platforms use a hostPath such as `/tank/hpc101/home/<user>`,
while FreeIPA's default automount map mounts user homes at `/home/<user>`.
`netboot-platform-home.service` recursively bind-mounts `/home` at the platform
path after autofs starts. Accessing either path then triggers the same
per-user Kerberos NFS mount.

Kubelet is ordered after this service. This avoids `DirectoryOrCreate` creating
an unrelated local directory when the authenticated NFS path is unavailable.
