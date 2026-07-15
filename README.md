# RISC-V Kubernetes Netboot

An experimental reference implementation for booting RISC-V Kubernetes workers
without local disks. A read-only network root is copied into tmpfs at boot;
small, per-node state is restored separately before Kubernetes becomes
available.

The project focuses on the parts that are usually omitted from netboot
examples:

- per-node persistent state for a disposable root filesystem;
- FreeIPA, SSSD, Kerberos and NFSv4 home-directory recovery;
- systemd ordering that prevents Kubernetes workloads from starting before the
  authenticated home path is usable;
- a bind-mounted Platform-compatible home path backed by autofs.

It is intentionally hardware- and site-neutral. Board MAC addresses, IP
addresses, DNS names, registries, credentials, bootstrap tokens and keytabs do
not belong in this repository.

## Design

```text
PXE / initramfs
  -> read-only rootfs over NFS
  -> copy rootfs to tmpfs
  -> mount this node's persistent state
  -> systemd
       -> restore FreeIPA client bundle
       -> SSSD + rpc-gssd + autofs
       -> bind /home at the Platform hostPath
       -> kubelet
```

See [docs/architecture.md](docs/architecture.md) for the state and security
model.

## Included components

- `scripts/restore-freeipa-client`: restores a node-local IPA client bundle
  from the persistent state mount.
- `scripts/mount-platform-home`: exposes autofs-managed `/home` at the path
  expected by a workload platform.
- `systemd/`: unit files and dependency ordering for both steps.

The caller must install the FreeIPA/SSSD/autofs/NFS client packages in its
rootfs and place `freeipa/client.tar` in each node's own state directory. The
bundle is expected to contain the files created by a successful
`ipa-client-install`, including the host keytab.

## Status

Experimental. The project has been exercised on diskless RISC-V Kubernetes
workers, but is not a turnkey distribution yet.

The licence has not been selected yet.
