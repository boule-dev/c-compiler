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

On Linux it needs glibc 2.38 or newer. The archives for macOS, Windows and Alpine Linux have a libLLVM of their own, and that for Windows also has clang.

Boule checks the SHA-256 checksum of the archive. What is published here is never changed; archives for more platforms may be added to a release.

## Making them

1. The workflow [build](.github/workflows/build.yml) makes all archives with the scripts `eng/build-c-compiler.sh` and `eng/port-c-compiler.sh` of Boule and prints their checksums. It publishes nothing.
2. The checksums go into `SUMS` in Boule's `c_compiler.rb`, in a pull request there.
3. The workflow [publish](.github/workflows/publish.yml), started by hand, adds the archives that Boule names and that are not here yet. It takes the files that `build` has made, so they are the ones that were tested,
   and stops if a checksum is another one.

The archives for macOS, Windows and Alpine Linux are made from those for Linux of the same version, which therefore have to be published first.
