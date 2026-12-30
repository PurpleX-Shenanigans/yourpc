<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./logo-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="./logo-light.png">
  <img alt="yourpc logo" src="./logo-light.png" width="200">
</picture>

> *Because JioPC sucks, and we deserve better free cloud desktop environments.*

`yourpc` is a lightweight, disposable, containerized Linux desktop (KDE Plasma) that runs seamlessly inside GitHub Codespaces and streams directly to your browser over secure Cloudflare Tunnels.

---

## ⚡ Quick Start Guide

Follow these simple steps to spin up your browser-based Cloud PC in under 2 minutes:

1. **Sign Up / Log In**  
   [Sign in](https://github.com/login) or [sign up](https://github.com/signup) to GitHub. Ignore if you are already signed in.

2. **Fork the Repository**  
   Fork this repository to your own account by clicking the **Fork** button at the top right
   > (btw, you can rename it to whatever you like).

4. **Launch Codespace**  
   In your forked repository:
   * Click the green **Code** button.
   * Switch to the **Codespaces** tab.
   * Click **Create codespace on main**.
   
5. **Initialize Container**  
   Wait a minute for GitHub Codespaces to finish building the environment container.

6. **Start Desktop Session**  
   Open the VS Code terminal inside Codespaces and run:
   ```bash
   ./startup.sh
   ```
   
7. **Connect via GitHub Workspaces**  
   * Wait for the script execution to output the generated URL.
   * Open the link in any web browser and log in with the generated credentials.
---

## 📌 Important Notes

* **Disposable Workspaces:** These workspaces are meant to be disposable; just delete desktop-data to start a fresh workspace
* **Password Generation:** By default, startup.sh will generate a random password every execution. You can set a password by [using this guide](https://youtu.be/rbaruOWG7WE)

---

## 🤝 Contributing

Found a bug or figured out a reliable trick to keep GitHub Codespaces awake longer? 

Pull requests and contributions are welcome! Feel free to open an issue or submit a PR to help improve `yourpc`.
