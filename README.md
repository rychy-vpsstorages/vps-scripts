# vps-scripts

Small, tested scripts and notes for running a Linux VPS. Each folder has its own README.

| Folder | What it does |
|---|---|
| [monitoring](monitoring/) | Disk and RAM alerts to your phone (ntfy + cron), and how to find out why a server went down |
| [cloudpanel](cloudpanel/) | Installing CloudPanel safely: hash check, admin before anyone else, first site from the CLI |
| [lemp-lamp](lemp-lamp/) | LEMP vs LAMP on Debian/Ubuntu: when to pick which, install commands, RAM check |
| [cloudflare](cloudflare/) | Cloudflare in front of nginx: real visitor IP (auto-updated ranges), fix for Error 520 on http://, quick fixes for other traps |
| [claude-code](claude-code/) | Claude Code on a VPS: fix for Ctrl+V over SSH from Windows, a CLAUDE.md rules template, safety rules |

Tested on Debian 12 and Ubuntu 24.04. Use at your own risk and read a script before you run it.

## Who we are

Maintained by [VPSStorages](https://www.vpsstorages.com/), a small VPS provider in Bulgaria. Longer write-ups and questions: [forum.vpsstorages.com](https://forum.vpsstorages.com/).

On our VPS, WordPress, LEMP, LAMP and CloudPanel come ready to use on a free `<name>.vpsstorages.com` subdomain with HTTPS, and the Monitoring add-on is free: [see the plans](https://www.vpsstorages.com/index-en.html).

---

🇧🇬 Кратки, проверени скриптове и бележки за Linux VPS. Подробни статии на български: [forum.vpsstorages.com](https://forum.vpsstorages.com/) · [www.vpsstorages.com](https://www.vpsstorages.com/)

## License

MIT
