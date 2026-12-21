# Whatsapp Launcher

This is a simple helper to launch a new instance of Ungoogled Chromium, with a separate profile, for Whatsapp Web.

There's a myriad of programs on Linux and similar OSes, that can help you "install" a website to your desktop, as if it were a native app. There's no magic in this installation process, it's just a desktop file that specifies an icon, the name, the description, and of course, how to run the program. 

Such installers usually comes with a simplified browser to render the website. Sometimes, they come bundled with an outdated runtime, and would fail to render website.

So, instead of writing a browser, I just run Ungoogled Chromium with a separate profile, with a special window class to lauch whatsapp web.

## Usage

```sh
whatsapp-launcher
```

## Home Manager

Add the flake as an input and import its module:

```nix
# flake.nix
inputs.whatsapp-launcher.url = "github:judiantara/whatsapp-launcher";

# home-manager configuration
imports = [ inputs.whatsapp-launcher.homeManagerModules.default ];

programs.whatsapp-launcher.enable = true;
```

This installs the `whatsapp-launcher` binary and its desktop entry.
