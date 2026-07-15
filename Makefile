.PHONY: lint

lint:
	sh -n scripts/restore-freeipa-client
	sh -n scripts/mount-platform-home
	test -f systemd/netboot-freeipa-restore.service
	test -f systemd/netboot-platform-home.service
	test -f systemd/sssd.service.d/10-netboot-freeipa.conf
	test -f systemd/autofs.service.d/10-netboot-freeipa.conf
	test -f systemd/rpc-gssd.service.d/10-netboot-freeipa.conf
	test -f systemd/kubelet.service.d/10-netboot-platform-home.conf
