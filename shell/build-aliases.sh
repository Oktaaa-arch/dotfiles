# ========================================================
# Binary Compile & Android APK Build Aliases / Helpers
# Compatible with Zsh and Bash on Termux (aarch64)
# ========================================================

# --- 1. COMPILE BINARY (C / C++ / NDK / CMake / Go / Rust) ---

# Compile C -> stripped optimized binary: cc-c main.c [output]
cc-c() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: cc-c <file.c> [output_name] [extra_flags...]"
        return 1
    fi
    local src="$1"
    shift
    local out="${src%.*}"
    if [[ -n "${1:-}" && "$1" != -* ]]; then
        out="$1"
        shift
    fi
    clang -O2 -Wall "$src" -o "$out" "$@" && strip "$out" 2>/dev/null || true
    [[ -f "$out" ]] && echo "Built: $out ($(du -h "$out" | awk '{print $1}'))"
}

# Compile C++20 -> stripped optimized binary: cc-cpp main.cpp [output]
cc-cpp() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: cc-cpp <file.cpp> [output_name] [extra_flags...]"
        return 1
    fi
    local src="$1"
    shift
    local out="${src%.*}"
    if [[ -n "${1:-}" && "$1" != -* ]]; then
        out="$1"
        shift
    fi
    clang++ -std=c++20 -O2 -Wall "$src" -o "$out" "$@" && strip "$out" 2>/dev/null || true
    [[ -f "$out" ]] && echo "Built: $out ($(du -h "$out" | awk '{print $1}'))"
}

# Compile C/C++ -> static standalone binary: cc-static main.c [output]
cc-static() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: cc-static <file.c|cpp> [output_name] [extra_flags...]"
        return 1
    fi
    local src="$1"
    shift
    local out="${src%.*}-static"
    if [[ -n "${1:-}" && "$1" != -* ]]; then
        out="$1"
        shift
    fi
    if [[ "$src" == *.cpp || "$src" == *.cc || "$src" == *.cxx ]]; then
        clang++ -std=c++20 -O2 -static "$src" -o "$out" "$@"
    else
        clang -O2 -static "$src" -o "$out" "$@"
    fi && strip "$out" 2>/dev/null || true
    [[ -f "$out" ]] && echo "Built static: $out ($(du -h "$out" | awk '{print $1}'))"
}

# Compile shared library (.so): cc-so lib.cpp [libout.so]
cc-so() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: cc-so <file.c|cpp> [output.so] [extra_flags...]"
        return 1
    fi
    local src="$1"
    shift
    local out="${src%.*}.so"
    if [[ -n "${1:-}" && "$1" != -* ]]; then
        out="$1"
        shift
    fi
    if [[ "$src" == *.cpp || "$src" == *.cc || "$src" == *.cxx ]]; then
        clang++ -std=c++20 -O2 -shared -fPIC "$src" -o "$out" "$@"
    else
        clang -O2 -shared -fPIC "$src" -o "$out" "$@"
    fi && strip "$out" 2>/dev/null || true
    [[ -f "$out" ]] && echo "Built shared lib: $out ($(du -h "$out" | awk '{print $1}'))"
}

# Compile with Android NDK arm64 (native Android binary, no Termux libs needed): cc-ndk main.cpp [out] [api=24]
cc-ndk() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: cc-ndk <file.c|cpp> [output_name] [api_level=24] [extra_flags...]"
        return 1
    fi
    local src="$1"
    shift
    local out="${src%.*}-android"
    local api="24"
    if [[ -n "${1:-}" && "$1" != -* ]]; then
        out="$1"
        shift
    fi
    if [[ -n "${1:-}" && "$1" =~ ^[0-9]+$ ]]; then
        api="$1"
        shift
    fi
    local ndk_bin="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/linux-arm64/bin"
    local compiler
    if [[ "$src" == *.cpp || "$src" == *.cc || "$src" == *.cxx ]]; then
        compiler="$ndk_bin/aarch64-linux-android${api}-clang++"
        "$compiler" -std=c++20 -O2 -static-libstdc++ "$src" -o "$out" "$@"
    else
        compiler="$ndk_bin/aarch64-linux-android${api}-clang"
        "$compiler" -O2 "$src" -o "$out" "$@"
    fi && "$ndk_bin/llvm-strip" "$out" 2>/dev/null || true
    [[ -f "$out" ]] && echo "Built Android NDK (API $api): $out ($(du -h "$out" | awk '{print $1}'))"
}

# Quick CMake + Ninja Release build: cm-build [source_dir=.]
cm-build() {
    local dir="${1:-.}"
    cmake -S "$dir" -B "$dir/build" -G Ninja -DCMAKE_BUILD_TYPE=Release && \
    cmake --build "$dir/build" -j"$(nproc)"
}

# Go & Rust release binary shortcuts
alias go-build='go build -ldflags="-s -w"'
alias rs-build='cargo build --release'

# Inspect binary details (arch, size, dynamic libs)
bin-info() {
    if [[ -z "${1:-}" || ! -f "$1" ]]; then
        echo "Usage: bin-info <binary_path>"
        return 1
    fi
    file "$1"
    ls -lh "$1"
    readelf -d "$1" 2>/dev/null | grep -E 'NEEDED|RPATH|RUNPATH' || echo "(statically linked or no dynamic section)"
}

# --- 2. BUILD & SIGN ANDROID APK ---

# Zero-Gradle fast APK builder & inspector
alias apkbuild='apk-build'
alias apkinspect='apk-build --inspect'
alias apkinstall='adb install -r'

# Align (16KB Android 15/16 compatible) + Sign + Verify any APK with debug.keystore
apksign() {
    if [[ -z "${1:-}" || ! -f "$1" ]]; then
        echo "Usage: apksign <input.apk> [output-signed.apk]"
        return 1
    fi
    local in_apk="$1"
    local out_apk="${2:-${in_apk%.apk}-signed.apk}"
    local tmp_aligned="${in_apk%.apk}.aligned.tmp.apk"
    local ks="$HOME/.android/debug.keystore"

    zipalign -P 16 -f 4 "$in_apk" "$tmp_aligned" && \
    apksigner sign \
        --ks "$ks" \
        --ks-key-alias androiddebugkey \
        --ks-pass pass:android \
        --key-pass pass:android \
        --out "$out_apk" \
        "$tmp_aligned" && \
    rm -f "$tmp_aligned" && \
    apksigner verify "$out_apk" && \
    echo "Signed & verified (16KB aligned): $out_apk ($(du -h "$out_apk" | awk '{print $1}'))"
}

# Gradle shortcuts (auto-uses ./gradlew if present, otherwise system gradle)
_run_gradle() {
    if [[ -x "./gradlew" ]]; then
        ./gradlew "$@"
    else
        gradle "$@"
    fi
}
alias gdebug='_run_gradle assembleDebug'
alias grelease='_run_gradle assembleRelease'
alias gclean='_run_gradle clean'
alias gbuild='_run_gradle build'

# Quick cheat-sheet command
buildhelp() {
    printf '\033[1;36m=== Binary Compile Aliases ===\033[0m\n'
    printf '  \033[1;32mcc-c\033[0m <file.c> [out]         Compile C (O2 + strip)\n'
    printf '  \033[1;32mcc-cpp\033[0m <file.cpp> [out]     Compile C++20 (O2 + strip)\n'
    printf '  \033[1;32mcc-static\033[0m <file> [out]      Compile binary static standalone\n'
    printf '  \033[1;32mcc-so\033[0m <file> [out.so]       Compile shared library .so\n'
    printf '  \033[1;32mcc-ndk\033[0m <file> [out] [api]   Compile native Android NDK arm64\n'
    printf '  \033[1;32mcm-build\033[0m [dir]              Build project CMake + Ninja\n'
    printf '  \033[1;32mgo-build\033[0m / \033[1;32mrs-build\033[0m         Build Go / Rust binary (release)\n'
    printf '  \033[1;32mbin-info\033[0m <binary>           Cek arsitektur, ukuran & shared libs\n'
    printf '\n\033[1;35m=== Android APK Build Aliases ===\033[0m\n'
    printf '  \033[1;33mapkbuild\033[0m [opts]             Build APK cepat tanpa Gradle (apk-build)\n'
    printf '  \033[1;33mapkinspect\033[0m <file.apk>       Audit APK (metadata, 16KB align, sign)\n'
    printf '  \033[1;33mapksign\033[0m <in.apk> [out.apk]  Zipalign 16KB + sign + verify APK\n'
    printf '  \033[1;33mapkinstall\033[0m <file.apk>       Install APK via ADB\n'
    printf '  \033[1;33mgdebug\033[0m / \033[1;33mgrelease\033[0m / \033[1;33mgclean\033[0m  Gradle assembleDebug / Release / clean\n'
}
