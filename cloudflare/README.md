# Cloudflare in front of an nginx site

Fixes for the traps we hit after putting Cloudflare in front of our own site and forum.

| File | What it does |
|---|---|
| [update-cloudflare-real-ip.sh](update-cloudflare-real-ip.sh) | Writes nginx's list of Cloudflare IP ranges from cloudflare.com/ips, so logs and fail2ban see the visitor's real IP. Tests with `nginx -t`, rolls back on failure |
| [http-to-https.conf](http-to-https.conf) | Port-80 block that fixes Cloudflare **Error 520** on `http://` |

## Real visitor IP instead of Cloudflare's

Without this, every visitor in `access.log` is a Cloudflare address (`104.16.x.x`, `172.64.x.x` ...) and fail2ban bans Cloudflare instead of the attacker.

```sh
curl -fsSL https://raw.githubusercontent.com/rychy-vpsstorages/vps-scripts/main/cloudflare/update-cloudflare-real-ip.sh -o /usr/local/sbin/update-cloudflare-real-ip.sh
chmod +x /usr/local/sbin/update-cloudflare-real-ip.sh
/usr/local/sbin/update-cloudflare-real-ip.sh --dry-run    # see what it would write
sudo /usr/local/sbin/update-cloudflare-real-ip.sh          # write /etc/nginx/conf.d/cloudflare-real-ip.conf, test, reload
```

Keep it current (Cloudflare changes the list rarely, but it does):

```sh
echo '30 4 * * 1 root /usr/local/sbin/update-cloudflare-real-ip.sh >/dev/null' | sudo tee /etc/cron.d/cloudflare-real-ip
```

- It trusts `CF-Connecting-IP` **only** from Cloudflare's ranges. Never use `set_real_ip_from 0.0.0.0/0`: then anyone can fake their IP with a header.
- If nothing changed, it does nothing. If `nginx -t` fails, it puts the old file back.
- If it gets a short or broken list from Cloudflare, it stops and changes nothing.
- Remove any other `real_ip_header` / `set_real_ip_from` lines for Cloudflare elsewhere in your nginx config, so there is one source of truth. Extra trusted proxies (e.g. `127.0.0.1`) go in a separate file, because this one is overwritten.
- Check: open your site, then `sudo tail -1 /var/log/nginx/access.log` should show your own public IP.

## Error 520 only on http://

`https://forum.example.com` works, `http://forum.example.com` gives **Error 520**. The subdomain had a server block only for port 443, so port-80 requests landed in a catch-all that closes the connection. Add [http-to-https.conf](http-to-https.conf) (or enable *SSL/TLS → Edge Certificates → Always Use HTTPS* in Cloudflare). Check:

```sh
curl -sI http://forum.example.com/ | head -3    # expect 301 and Location: https://...
```

## Other traps (quick)

- **"[email protected]" instead of an email:** Scrape Shield → Email Address Obfuscation → Off, or wrap content in `<!--email_off-->` ... `<!--/email_off-->`.
- **Old version after a change:** bump `style.css?v=8` for CSS/JS, *Purge Cache* for HTML. Check with `curl -sI https://www.example.com/style.css | grep -i cf-cache-status`.
- **Web Analytics shows 0:** not "excluding EU", and allow `static.cloudflareinsights.com` (script-src) and `cloudflareinsights.com` (connect-src) in your CSP.

Full write-up: [English](https://forum.vpsstorages.com/viewtopic.php?t=151) · [Български](https://forum.vpsstorages.com/viewtopic.php?t=150)

Tested on Debian 12 / Ubuntu 24.04 with nginx. Use at your own risk and read a script before you run it.
