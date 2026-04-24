# Publishing this fork on GitHub

This tree started as a clone of [maharmstone/btrfs](https://github.com/maharmstone/btrfs) (WinBtrfs). After setup below, **`origin`** is your GitHub fork (or new repo) and **`upstream`** is the original project.

The maintained public fork for this line of work is **[joshschools/dangerbtrfs](https://github.com/joshschools/dangerbtrfs)**; substitute your own URL below if you fork again.

## 1. Create the GitHub repository

1. On GitHub: **New repository** (e.g. `dangerbtrfs` or `winbtrfs-fork`).
2. Choose **public** (or private if you prefer).
3. **Do not** add a README, `.gitignore`, or license (avoids merge noise). Create empty.

## 2. Remotes (one-time on this clone)

If you still have `origin` pointing at `maharmstone/btrfs`, rename it and add yours:

```bash
cd /path/to/this/repo
git remote rename origin upstream
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
# or SSH:
# git remote add origin git@github.com:YOUR_USERNAME/YOUR_REPO.git
git remote -v
```

You should see:

- `origin` → your repo  
- `upstream` → `https://github.com/maharmstone/btrfs.git`

## 3. Push branches

Default branch here is **`master`** (matches upstream). Push it:

```bash
git push -u origin master
```

To use **`main`** on GitHub instead:

```bash
git branch -m master main
git push -u origin main
```

Then set the default branch to `main` in the GitHub repo **Settings → General**.

## 4. Submodules (important for clones)

This project vendors **zstd** and **zlib** as submodules. Tell contributors to clone with:

```bash
git clone --recursive https://github.com/YOUR_USERNAME/YOUR_REPO.git
```

If they already cloned without submodules:

```bash
git submodule update --init --recursive
```

Optional: enable **“Always suggest updating submodules”** in your own workflow; CI could check submodule presence later.

## 5. Staying current with upstream

```bash
git fetch upstream
git merge upstream/master
# or: git rebase upstream/master
git push origin master
```

Resolve conflicts as usual; prefer sending substantive fixes **upstream** when they belong in WinBtrfs for everyone.

## 6. Releases (optional)

GitHub **Releases** can attach your signed or unsigned `btrfs.sys` / zip. Test-signed builds are for development only; say so in release notes. For binaries that match upstream signing policy, see upstream releases or your own attestation pipeline.
