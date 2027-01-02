# UnixDev
You don't need to change your Linux distro in order to develop on that distro. With UnixDev, you can run a Linux distro right in a Docker container. No installing various packages. Just one script.
## Installing UnixDev
-------------------------------------------------------------------------------------------------------------------------------
1. Install with curl:
   ```bash
   curl -fsSL https://concordservices.github.io/unixdev/install.sh | bash
   ```
2. Run `sudo devsetup` and follow the setup prompts. Choose your preferred distro from the list that opens up. UnixDev will open a shell that either shows the `dev>` prompt (meaning you are logged in as `root`) or the `root@unixdev-distro_name` prompt. Type `exit` to exit the session and save the container state, or `devswitch` to wipe out the container and choose another distro. (Note: after you run `devswitch`, type `exit` to finish wiping the container out and choose another distro.)
That's it! You have now completed the installation process of UnixDev.
Follow INSTRUCTIONS.md for more.
-------------------------------------------------------------------------------------------------------------------------------

