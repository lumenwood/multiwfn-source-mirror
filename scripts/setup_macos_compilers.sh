#!/usr/bin/env bash
set -euo pipefail

arch="$(uname -m)"
case "$arch" in
  arm64)
    gcc_formula=gcc
    brew install "$gcc_formula"
    gcc_major="$(brew list --versions "$gcc_formula" | awk '{print $2}' | cut -d. -f1)"
    ;;
  x86_64)
    gcc_formula=gcc@15
    gcc_major=15
    ;;
  *)
    echo "Unsupported macOS architecture: $arch" >&2
    exit 1
    ;;
esac

gcc_prefix="$(brew --prefix "$gcc_formula")"
test -x "$gcc_prefix/bin/gcc-$gcc_major"
test -x "$gcc_prefix/bin/gfortran-$gcc_major"
runtime_library="$("$gcc_prefix/bin/gcc-$gcc_major" -print-file-name=libemutls_w.a)"
test -f "$runtime_library"
runtime_library_directory="$(dirname "$runtime_library")"
{
  echo "GCC_ROOT=$gcc_prefix"
  echo "GUI_CC=$gcc_prefix/bin/gcc-$gcc_major"
  echo "FC=$gcc_prefix/bin/gfortran-$gcc_major"
  echo "LIBRARY_PATH=$runtime_library_directory:$gcc_prefix/lib/gcc/$gcc_major:$gcc_prefix/lib"
  echo "PKG_CONFIG_PATH=$(brew --prefix flint)/lib/pkgconfig:$(brew --prefix gmp)/lib/pkgconfig:$(brew --prefix mpfr)/lib/pkgconfig"
  if [[ "$arch" == x86_64 ]]; then
    runtime_library_path="$gcc_prefix/lib/gcc/$gcc_major:$gcc_prefix/lib"
    echo "DYLD_LIBRARY_PATH=$runtime_library_path"
  fi
} >> "$GITHUB_ENV"
