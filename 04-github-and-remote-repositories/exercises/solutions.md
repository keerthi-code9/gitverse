[← Exercises](./README.md) | [Module 04](../README.md) | [Answer Key](./answers.md)

# Module 04 — Exercise Solutions

---

## Solution 04.1

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main server.git
git clone server.git dev-a
cd dev-a
printf '1\n' > a.txt && git add a.txt && git commit -m "C1"
git push -u origin main
printf '2\n' > b.txt && git add b.txt && git commit -m "C2"
git status -sb
git branch -vv
git push
git branch -vv
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 04.2

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main repo.git
git clone repo.git seed
cd seed
for i in 1 2 3; do
  printf "v$i\n" > file.txt && git add file.txt && git commit -m "C$i"
done
git push -u origin main
cd "$WORK_DIR"

git clone repo.git full-copy
git clone --depth 1 "file://$WORK_DIR/repo.git" shallow-copy
git -C full-copy rev-list --count HEAD
git -C shallow-copy rev-list --count HEAD
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 04.3

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main fork.git
git init --bare -b main mainline.git
git init -b main app
cd app
git remote add origin ../fork.git
git remote add upstream ../mainline.git
git remote -v
git remote rename upstream canonical
git remote remove canonical
git remote -v
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 04.4

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main server.git
git clone server.git alice
git -C alice commit --allow-empty -m "C1"
git -C alice push -u origin main
git clone server.git bob

printf 'a\n' > alice/alice.txt && git -C alice add alice.txt && git -C alice commit -m "Alice"
git -C alice push origin main

printf 'b\n' > bob/bob.txt && git -C bob add bob.txt && git -C bob commit -m "Bob"
git -C bob push origin main || true
git -C bob pull --rebase
git -C bob log --oneline
git -C bob push origin main
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 04.5

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main server.git
git clone server.git alice
git -C alice commit --allow-empty -m "C1"
git -C alice push -u origin main
git clone server.git bob

git -C alice switch -c feat/temp
git -C alice push -u origin feat/temp
git -C bob fetch origin

git -C alice switch main
git -C alice push origin --delete feat/temp
printf 'update\n' > alice/u.txt && git -C alice add u.txt && git -C alice commit -m "C2"
git -C alice push origin main

git -C bob fetch origin --prune
git -C bob log --oneline main..origin/main
git -C bob branch -r
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 04.6

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main server.git
git clone server.git alice
git -C alice commit --allow-empty -m "C1"
git -C alice push -u origin main
git clone server.git bob

printf 'a\n' > alice/alice.txt && git -C alice add alice.txt && git -C alice commit -m "C2"
git -C alice push origin main

printf 'b\n' > bob/bob.txt && git -C bob add bob.txt && git -C bob commit -m "C3"
git -C bob pull --rebase
git -C bob log --oneline --graph
cd ~ && rm -rf "$WORK_DIR"
```

---

## Solution 04.7

```bash
WORK_DIR=$(mktemp -d)
ssh-keygen -t ed25519 -C "test@example.com" -f "$WORK_DIR/demo_key" -N ""
ls -la "$WORK_DIR"
cat "$WORK_DIR/demo_key.pub"
rm -rf "$WORK_DIR"
```

`demo_key` stays strictly private on your machine; `demo_key.pub` is safe to add to GitHub SSH Settings.

---

## Solution 04.8

```bash
WORK_DIR=$(mktemp -d)
cd "$WORK_DIR"
git init --bare -b main upstream.git
git clone upstream.git maintainer
git -C maintainer commit --allow-empty -m "C1"
git -C maintainer push -u origin main

git clone --bare upstream.git my-fork.git
git clone my-fork.git local-dev
git -C local-dev remote add upstream "$WORK_DIR/upstream.git"

git -C maintainer commit --allow-empty -m "C2"
git -C maintainer push origin main

git -C local-dev fetch upstream
git -C local-dev switch main
git -C local-dev merge --ff-only upstream/main
git -C local-dev push origin main
git -C local-dev log --oneline -2
cd ~ && rm -rf "$WORK_DIR"
```
