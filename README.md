# apt repository for Kubetaro

[Kubetaro](https://github.com/samytsb/kubetaro) is a desktop client for Kubernetes. This
repository lets apt install it and keep it up to date, on Ubuntu 24.04, Debian 13 and later
(x86_64).

```sh
sudo wget -O /etc/apt/keyrings/kubetaro.asc https://samytsb.github.io/apt/kubetaro.asc
sudo wget -O /etc/apt/sources.list.d/kubetaro.sources https://samytsb.github.io/apt/kubetaro.sources
sudo apt update
sudo apt install kubetaro
```

The first command fetches the key that signs the packages, the second tells apt where they
are. New versions then come with the rest of your updates.

To remove the app and the repository:

```sh
sudo apt remove kubetaro
sudo rm /etc/apt/keyrings/kubetaro.asc /etc/apt/sources.list.d/kubetaro.sources
```

If something breaks, open an issue in
[samytsb/kubetaro](https://github.com/samytsb/kubetaro/issues).

## After a release of Kubetaro

Nothing to do: every day, the Repository workflow looks for a new release. It takes the `.deb`
of the last ten, signs the index, publishes it and installs the app from it. To have it at
once:

```sh
gh workflow run repository.yml --repo samytsb/apt
```

GitHub stops the daily run after 60 days without a commit here. It can be turned on again in
Actions > Repository.
