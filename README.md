# The C compiler of Boule

[Boule](https://github.com/boule-dev/boule), a Ruby compiler for .NET, downloads an archive from the [releases](https://github.com/boule-dev/c-compiler/releases) here the first time
that `boule gem install` has to compile the C extension of a gem. There is no need to download one yourself.

An archive has, for one platform:

| Directory | What |
|---|---|
| `rilica` | [Rilica](https://github.com/mayuki/Rilica), which turns LLVM bitcode into .NET code, with libLLVM and the libraries that it needs |
| `musl` | the C library [musl](https://musl.libc.org), compiled to bitcode, and its headers |
| `ruby` | the C headers of [Ruby](https://www.ruby-lang.org) |
| `licenses` | the licences of the parts. Those of Rilica and Ruby are in their directories |

It needs glibc 2.38 or newer. The script `eng/build-c-compiler.sh` of Boule makes the archives, and Boule checks their SHA-256 checksums. A release is never changed.
