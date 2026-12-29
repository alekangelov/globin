#!/bin/sh
# Builds the Linux app and the command line version into build/linux.
# Needs blood and clang on the PATH, and WGPU set to an unpacked wgpu-native release (include/ and lib/).
set -e
cd "$(dirname "$(readlink -f "$0")")/.."
[ -f "$WGPU/lib/libwgpu_native.so" ] || { echo "Set WGPU to the folder of an unpacked wgpu-native release." >&2; exit 1; }
out=build/linux; mkdir -p $out
# The window toolkit takes wgpu through compiler options, and Blood only accepts a compiler and headers
# from one folder tree. So clang's own folder gets the wgpu files and a small wrapper, once.
prefix=$(dirname "$(dirname "$(readlink -f "$(command -v clang)")")")
if [ ! -x "$prefix/bin/wgpu-clang" ]; then
    [ -w "$prefix/bin" ] || { echo "Run this once as a user who may write to $prefix." >&2; exit 1; }
    mkdir -p "$prefix/include"; cp -r "$WGPU/include/webgpu" "$prefix/include/"; cp "$WGPU/lib/libwgpu_native.so" "$prefix/lib/"
    cat > "$prefix/bin/wgpu-clang" <<W
#!/bin/sh
exec "$prefix/bin/clang" -DUI_LINUX_HAS_WGPU=1 -I"$prefix/include" -L"$prefix/lib" '-Wl,-rpath,\$ORIGIN' "\$@"
W
    chmod +x "$prefix/bin/wgpu-clang"
fi
blood build globin.cli.main --release -o $out/globin-cli
BLOOD_CC="$prefix/bin/wgpu-clang" blood build globin.main.main --release -o $out/globin
cp "$WGPU/lib/libwgpu_native.so" linux/globin.sh assets/globin.png $out/
echo "built $out/globin and $out/globin-cli"
