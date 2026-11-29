# iPhone Hotspot Proxy

Send all of your Mac's internet through your iPhone, so it goes out as the phone's own traffic instead of as hotspot traffic.

It's free and wireless, and needs no jailbreak or developer account. Every app on the Mac is covered, including browsers, the terminal, Git and video calls.

**You need:** an iPhone with [iSH](https://apps.apple.com/app/ish-shell/id1436902243) (free) and a Mac with [Homebrew](https://brew.sh).

## Quick start

**1. iPhone.** Open iSH and run:

```
apk add git
git clone https://github.com/archi-max/iphone-hotspot-proxy
sh iphone-hotspot-proxy/iphone/install.sh
```

Then go to **Settings → iSH → Location** and choose **Always**. This keeps iSH running when you leave the app.

**2. Mac.** Connect the Mac to your iPhone's hotspot, then run in Terminal:

```
git clone https://github.com/archi-max/iphone-hotspot-proxy
bash iphone-hotspot-proxy/mac/install.sh
```

That's it. From now on, your Mac turns this on by itself whenever it joins your iPhone hotspot.

## Every day

1. Connect your Mac to your iPhone's hotspot.
2. On the iPhone, open iSH and type `phoneproxy`, or tap the button below.
3. Lock the phone and get to work.

## Is it working?

- **Mac:** open the **Hotspot Proxy** app (search "Hotspot" in Spotlight). Green means all good; orange tells you what to do. It also shows live speed. In Terminal: `phoneproxy`.
- **iPhone:** in iSH, type `phoneproxy status`.
- Both have `phoneproxy help`.

## One-tap button (optional)

Only if you'd rather tap than type. This turns on SSH on the phone (key login only, no passwords) so the shortcut can start the proxy. Skip it and nothing extra runs.

1. In iSH, run `sh iphone-hotspot-proxy/iphone/button-setup.sh`.
2. Add [this shortcut](https://www.icloud.com/shortcuts/87494dcf29224221ab55c2241aab5642).
3. Open it, tap the **Run Script Over SSH** step, and check that **User** is actually filled in as `root`. The grey text there is only a hint.
4. Tap **SSH Key → Share Public Key → Copy**. Then in iSH, type `echo '` and paste the key, followed by `' >> ~/.ssh/authorized_keys`.
5. Add the shortcut to your Home Screen.

## Good to know

- **If the phone side stops**, your Mac goes back to the normal hotspot within about 30 seconds, so you never lose internet.
- **Speed:** iSH runs slower than a normal app. Expect around 50–80 Mbit/s.
- **Privacy:** anyone you let onto your hotspot could also use the proxy. Only share your hotspot with people you trust.
- **Your carrier's rules:** check your plan's terms before relying on this.
- **To remove the button:** in iSH, run `sh iphone-hotspot-proxy/iphone/button-setup.sh remove`.
- **To uninstall on the Mac:** run `bash iphone-hotspot-proxy/mac/uninstall.sh`.

## Credits

The phone side is [microsocks](https://github.com/rofl0r/microsocks) by rofl0r (MIT), with UDP support added for calls and fast websites. The Mac side uses [mihomo](https://github.com/MetaCubeX/mihomo), installed through Homebrew. See [NOTICE](NOTICE).

MIT License.
