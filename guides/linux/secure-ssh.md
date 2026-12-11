# Secure SSH on Linux

This guide describes a cautious baseline for securing an SSH server you administer. Exact paths and options can vary by distribution and OpenSSH version; check the local manual pages before applying changes.

> **Important:** Keep an existing administrative session open while testing a new SSH connection. A bad SSH configuration or firewall rule can lock you out of a remote machine. For cloud servers, confirm you have console or recovery access first.

## 1. Check the service and configuration

On most systemd-based distributions:

```sh
sudo systemctl status ssh --no-pager
```

Some distributions name the service `sshd` instead:

```sh
sudo systemctl status sshd --no-pager
```

Find the active configuration path in your distribution's documentation. The main file is commonly `/etc/ssh/sshd_config`; included files under `/etc/ssh/sshd_config.d/` may override or supplement it.

Before editing, make a root-only backup:

```sh
sudo cp -a /etc/ssh/sshd_config "/etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)"
```

If your setup relies on drop-in files, back those up as well.

## 2. Set up key-based access first

On your client, create a key if you do not already have one. Ed25519 is a common modern choice where supported:

```sh
ssh-keygen -t ed25519
```

Install the public key for your account (the exact command may vary):

```sh
ssh-copy-id username@server.example
```

Open a **second terminal** and verify that key-based login works before changing password or root-login settings:

```sh
ssh username@server.example
```

Never copy or share the private key file (usually `~/.ssh/id_ed25519`). Only the matching `.pub` public key belongs on the server.

## 3. Apply a conservative server configuration

Edit the active server configuration with a root-owned editor. Review existing values and distribution-specific drop-ins before adding options. A common baseline is:

```text
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
```

Only set `PasswordAuthentication no` **after** you have successfully tested key-based login in a second session and confirmed you have a recovery route. If an account or automation still requires password authentication, plan and test the migration before disabling it.

Do not change the SSH port as a substitute for authentication controls. If you do change it, update the firewall and any cloud security-group rules first, and test the new port before closing your current session.

## 4. Validate before reloading

Check the configuration syntax before applying it:

```sh
sudo sshd -t
```

No output generally indicates that the syntax check passed. If it reports an error, fix the file and run the test again. To inspect effective settings, `sshd -T` can help; account for `Match` blocks and distribution-specific configuration.

If validation succeeds, reload the service using the service name for your distribution:

```sh
sudo systemctl reload ssh
```

Or, where the service is named `sshd`:

```sh
sudo systemctl reload sshd
```

If reload is unavailable, consult your distribution's service documentation rather than restarting blindly on a remote host.

## 5. Verify and recover

1. Keep the original session open.
2. From another terminal, make a fresh SSH connection using the intended account and key.
3. Confirm required administrative access works (for example, `sudo -v`).
4. Check the SSH service logs if login fails; common commands include `journalctl -u ssh` or `journalctl -u sshd`.
5. If access is broken, use the still-open session or your provider's console/recovery mechanism to restore the backup, validate with `sshd -t`, and reload the service.

## Further reading

- `man sshd_config` — server configuration options on the installed system.
- `man sshd` — server behavior and command-line options.
- [OpenSSH manual pages](https://www.openssh.com/manual.html) — upstream documentation.

Check the installed OpenSSH version and your distribution's guidance: option support and defaults can differ.
