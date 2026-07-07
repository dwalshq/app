# Conda Package

A kdb-x module can be loaded as a conda package into your q session using [qmamba](https://github.com/KxSystems/qmamba).

You can use Rattler, a cross platform conda package builder, to build a [conda package](https://docs.conda.io/projects/conda/en/stable/user-guide/concepts/packages.html). Other conda package builders are available and can be used.

Rattler can be installed using [micromamba](https://mamba.readthedocs.io/en/latest/).

## Building

### Building a conda package

Install [Micromamba](https://mamba.readthedocs.io/en/latest/index.html):

=== ":fontawesome-solid-desktop: Linux and macOS"

    ```bash
    "${SHELL}" <(curl -L micro.mamba.pm)
    ```

=== ":fontawesome-solid-desktop: Windows"

    ```bash
    Invoke-Expression ((Invoke-WebRequest -Uri https://micro.mamba.pm/install.ps1 -UseBasicParsing).Content)
    ```

Create a new environment for building, e.g. `build`:
```Bash
micromamba create --name build
micromamba activate build
```
Install [rattler-build](https://github.com/prefix-dev/rattler-build) and [rattler-index](https://github.com/conda-forge/rattler-index-feedstock)

> [!NOTE]
> **Conda channel defaults**
> If you want to avoid using anaconda.com and rely on the open source conda-forge you can update you `~/.condarc` file to look like
```bash
$ cat ~/.condarc
channels:
  - conda-forge
  - nodefaults
```

```Bash
micromamba install rattler-build rattler-index -c conda-forge
```

Build the package

> [!NOTE]
> **Sample recipe**
> If you want to see a template recipe take a look at one of our [open source modules](https://github.com/KxSystems/fusionx).

```bash
cd recipe
rattler-build build
```

Publish the package
> [!NOTE]
> **Channel to publish**
> You can publish your package to different channels. For illustrations we are publishing to a channel on a local file system. You could also publish to a conda channel such as anaconda.org.

```bash
mkdir /tmp/mychannel
rattler-index -f fs /tmp/mychannel/
rattler-build publish output/linux-64/q-kx-fusionx-1.2.1-hb0f4dca_0.conda --to file:///tmp/mychannel
```

#### Testing
Install the module
```q
qmamba:use`kx.qmamba
qmamba.create "myenv";
qmamba.activate "myenv"; 
qmamba.search `SPECS`CHANNEL!(enlist "q-kx*";enlist"file://tmp/mychannel/linux-64/")
qmamba.install `SPECS`CHANNEL!(enlist "q-kx-fusionx";("file://tmp/mychannel/linux-64/";"conda-forge"))
```

Load the printf module.
```
q)pcre2:use`fusion:pcre2
q)pcre2
version| code
match  | code
replace| code
compile| code
```

### Building from source

If you want to install without using the conda package, you can follow the steps below

```bash
git clone git@github.com:KxSystems/fusionx.git
cd fusionx
make
```

The `.so` file created can now be used
```
$ ls -al /home/user/fusionx/fusion.li64.so
-rwxr-xr-x 1 user user 54824 Jul  7 11:30 fusion.li64.so
```

#### Testing
Install the module
```q
/ QPATH=/home/user/fusionx/
pcre2:use`fusion:pcre2
pcre2
version| code
match  | code
replace| code
compile| code
```

## Links
* [rattler-build | rattler.build](https://rattler.build/latest/)
\ No newline at end of file
