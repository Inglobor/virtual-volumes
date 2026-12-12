# Virtual Volumes

Umbrella repository for Virtual Volumes suite (runtime, plugins, auxilliary repositories)

## What is Virtual Volumes

### At glance

Virtual Volumes is an implementation of a virtual file system (a volume) and relevant management logic. Volume is defined in terms of _content layers_ which represent arbitrary content sources. Layers can implement on-demand content provision and the volume can therefore _represent arbitrarily large amount of content_ without actually needing all the content available locally/nearby.

Two main currently supported layer types are:
- _local_ for local _modifications_ done to the volume
- _perforce_ for content coming from P4 repositories (as flat depot/stream content or based on workspace)

### Example scenario

VV originates in game dev build environment where substantial amounts of source content may need to be present for build processes. Typical volume there could look like:
- _perforce_ layer representing depot content at currently built revision
- _local_ layer representing build artifacts

Such a volume could then be used like this:
1. _Perforce_ layer figures out content structure without necessarilly pulling it from the server in full
2. Volume gets mounted to host operating system (e.g. to specific folder)
3. Build processes are running on the volume and only force the _perforce_ layer to pull content from server when the content is actually read; any artifacts written by such processes get created in _local_ layer

That's it in a nutshell. It's just somewhat more complicated in real world to make sure _performance is reasonable_.

Disclaimer: no guarantees provided, use at your own risk.

## Development status and roadmap

TL;DR; VV is stable enough for production usage but not mature.

### Current status

First things first: VV is a pet project. I have a day job and other life, and don't pour _infinite time and resources_ into VV. That said VV current feature set is production-useable if the feature set meets the need. It's _rough around the edges_, or _not mature enough_ if you will. Code is dirty, some things are largely unoptimized, error handling and logging is sub-optimal at times etc.

### Future work

The bulk of curently intended "progressive" feature work goes towards _more layer types_ (likes of _S3_, _git_, or _lore_). This is going to include conversion of current layer architecture into plugin-based.

The "other half" includes optimizations & cleanup all across the board. And fixing stuff.

## How to use

TODO: Docs

## Dependencies & honorable mentions

VV runtime itself depends just on .NET framework. However, platform-specific mount adapters depend on adapter-specific middlewares:
- [WinFSP](https://github.com/winfsp/winfsp)
- [FUSE](https://github.com/libfuse/libfuse)
- [MacFuse](https://github.com/macfuse)

Other dependencies:
- Perforce layers are levaraging P4 API by [Perforce](https://www.perforce.com/)

## Repositories

| Component | Repository | License | Description |
| :--- | :--- | :--- | :--- |
| **Core VV runtime** | [Inglobor/virtual-volumes-core](https://github.com/Inglobor/virtual-volumes-core) | GPL-3.0 | Management and volume content runtime, and layer implementations |
| **WinFSP adapter** | [Inglobor/virtual-volumes-WinFSP](https://github.com/Inglobor/virtual-volumes-WinFSP) | Apache 2.0 | Windows mount adapter leveraging WinFSP |
| **FUSE adapter** | [Inglobor/virtual-volumes-FUSE](https://github.com/Inglobor/virtual-volumes-FUSE) | Apache 2.0 | Linux & Mac mount adapter leveraging FUSE/MacFUSE |

## Origins

TODO