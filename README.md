> [!IMPORTANT]
> **This branch is the Windows port of tt-mlir, for the [tt-wind](https://github.com/SoakLab/tt-wind) driver** (Windows 11,
> Blackhole p150a). A community project, not made or supported by Tenstorrent.
>
> - **Start here: [windows/README.md](windows/README.md)** (versions, build, use, what was tested, what is not ported) · [한국어 안내](windows/README.ko.md)
> - It needs [ttnn for Windows](https://github.com/SoakLab/tt-metal/tree/p150-windows/windows). The versions on PyPI are for
>   Linux only.
> - Not sure which of the Windows ports you need? [Which parts you need](https://github.com/SoakLab/tt-wind/blob/p100-p150/docs/which.md) · [무엇이 필요한가요](https://github.com/SoakLab/tt-wind/blob/p100-p150/docs/which.ko.md)
> - Questions and problems with the Windows port: [open an issue here](https://github.com/SoakLab/tt-mlir/issues), not at Tenstorrent.
>
> Below is upstream's text for Linux, unchanged.

[![Tests][tests badge]][tests]
[![Codecov][codecov badge]][codecov]
[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/tenstorrent/tt-mlir)

<div align="center">

<h1>

[Hardware](https://tenstorrent.com/cards/) | [Documentation](https://docs.tenstorrent.com/tt-mlir/) | [Discord](https://discord.gg/tenstorrent) | [Join Us](https://tenstorrent.com/en/careers) | [Bounty $](https://github.com/tenstorrent/tt-mlir/issues?q=is%3Aissue%20state%3Aopen%20label%3Abounty)

</h1>

<img src="./docs/public/images/tt-mlir-logo.png" alt="ttmlir logo" height="230"/>

<br>

tt-mlir is a compiler project aimed at defining MLIR dialects to abstract compute on Tenstorrent AI accelerators.
It is built on top of the [MLIR](https://mlir.llvm.org/) compiler infrastructure and targets [TTNN](https://github.com/tenstorrent/tt-metal).

For more information on the project, see https://tenstorrent.github.io/tt-mlir/.

</div>
<br>

-----
# Quick Links
- [Getting Started](https://docs.tenstorrent.com/tt-mlir/getting-started.html)
- [Tools](https://tenstorrent.github.io/tt-mlir/tools.html)
- [Additional Reading](https://tenstorrent.github.io/tt-mlir/additional-reading.html)

-----
# What is this Repo?

tt-mlir is an open-source compiler framework that is used to compile and optimize machine learning models for Tenstorrent's custom AI hardware, such as Wormhole and Blackhole. Built on top of LLVM’s MLIR, it defines custom dialects and transformation passes tailored for Tenstorrent's architectures. It enables efficient translation of models from front-end dialects, such as StableHLO, into binaries optimized for Tenstorrent accelerators.

-----
# Project Goals

- **Generality**: Support a wide range of AI models and workloads including training
- **Scalable**: First class primitives to describe scaling to multichip systems
- **Performant**: Enable great out of the box performance
- **Tooling**: Enable human in the loop guided compiler optimization
- **Open Source**: All project development is done in the open

[codecov]: https://codecov.io/gh/tenstorrent/tt-mlir
[tests]: https://github.com/tenstorrent/tt-mlir/actions/workflows/on-push.yml?query=branch%3Amain
[codecov badge]: https://codecov.io/gh/tenstorrent/tt-mlir/graph/badge.svg
[tests badge]: https://github.com/tenstorrent/tt-mlir/actions/workflows/on-push.yml/badge.svg?query=branch%3Amain

-----
# Related Tenstorrent Projects
- [tt-forge-onnx](https://github.com/tenstorrent/tt-forge-onnx)
- [tt-xla](https://github.com/tenstorrent/tt-xla)
- [tt-forge](https://github.com/tenstorrent/tt-forge)
- [tt-metalium](https://github.com/tenstorrent/tt-metal)
- [tt-tvm](https://github.com/tenstorrent/tt-tvm)
- [tt-torch](https://github.com/tenstorrent/tt-torch) - (deprecated)

-----
# Tenstorrent Bounty Program Terms and Conditions

This repo is a part of Tenstorrent’s bounty program. If you are interested in helping to improve tt-forge, please make sure to read the [Tenstorrent Bounty Program Terms and Conditions](https://docs.tenstorrent.com/bounty_terms.html) before heading to the issues tab. Look for the issues that are tagged with both “bounty” and difficulty level!
